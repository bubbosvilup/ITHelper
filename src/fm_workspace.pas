unit fm_workspace;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, Graphics, Types,
  fpjson, fm_jobs, fm_board_data;
type
  TWorkspaceForm = class;
  TCircleButton = class(TCustomControl)
  private FDocument: Boolean;
  protected
    procedure Paint; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(TheOwner: TComponent); override;
    property DocumentIcon: Boolean read FDocument write FDocument;
    property OnClick;
    property Color;
  end;
  TCommandCard = class(TPanel)
  private
    FWorkspace: TWorkspaceForm;
    FID: string;
    FCommand: TMemo;
    FStatus: TLabel;
    FHeader: TPanel;
    procedure CommandChanged(Sender: TObject);
    procedure CopyClick(Sender: TObject);
    procedure NotesClick(Sender: TObject);
    procedure StatusClick(Sender: TObject);
    procedure RemoveClick(Sender: TObject);
    procedure DragDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
    procedure DragMove(Sender: TObject; Shift: TShiftState; X,Y: Integer);
    procedure DragUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
    procedure HeaderKey(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor CreateForCard(Workspace: TWorkspaceForm; Data: TJSONObject);
    procedure RefreshStatus;
    property InstanceID: string read FID;
    property CommandMemo: TMemo read FCommand;
  end;
  TWorkspaceForm = class(TForm)
  private
    FJob: TJob;
    FModel: TBoardModel;
    FCardControls: TList;
    FLoading, FReturnToMenu, FDragging: Boolean;
    FHeader, FGeneral, FInspector, FBottom: TPanel;
    FDescription: TEdit;
    FGeneralNotes, FHistory, FIndividualNotes: TMemo;
    FClock, FSaveStatus, FInspectorTitle: TLabel;
    FSearch: TEdit; FResults, FProcedures: TListBox;
    FStates: TRadioGroup; FUndo: TButton;
    FSaveTimer, FClockTimer: TTimer;
    FSurface: TScrollBox;
    FSelectedID: string;
    FDragCard: TCommandCard; FDragStart: TPoint;
    FOldX, FOldY, FDropX, FDropY: Integer;
    procedure Edited(Sender: TObject);
    procedure Changed;
    procedure Autosave(Sender: TObject);
    procedure ClockTick(Sender: TObject);
    procedure Closing(Sender: TObject; var CanClose: Boolean);
    procedure ReturnClick(Sender: TObject);
    procedure GeneralClick(Sender: TObject);
    procedure GeneralResize(Sender: TObject);
    procedure BottomResize(Sender: TObject);
    procedure SearchChanged(Sender: TObject);
    procedure ImportOne(Sender: TObject);
    procedure ImportGroup(Sender: TObject);
    procedure UndoClick(Sender: TObject);
    procedure StatesChanged(Sender: TObject);
    procedure IndividualChanged(Sender: TObject);
    procedure HideInspector(Sender: TObject);
    procedure ImportIndices(const Indices: array of Integer; AsProcedure: Boolean);
    procedure RebuildAsync(Data: PtrInt);
  public
    constructor CreateForJob(TheOwner: TComponent; Job: TJob);
    destructor Destroy; override;
    procedure RebuildCards;
    function SavePending: Boolean;
    procedure ShowDetails(const ID: string; Notes: Boolean);
    procedure BeginDragCard(Card: TCommandCard; X,Y: Integer);
    procedure UpdateDragCard(X,Y: Integer);
    procedure EndDragCard;
    property Model: TBoardModel read FModel;
    property Surface: TScrollBox read FSurface;
    property ReturnToMenu: Boolean read FReturnToMenu;
  end;
implementation
uses Dialogs, Clipbrd, LCLType, fm_identity, Math, LazUTF8;

constructor TCircleButton.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner); Width := 32; Height := 32; TabStop := True;
  Cursor := crHandPoint;
end;
procedure TCircleButton.Paint;
var R: TRect; C: TColor;
begin
  if Enabled then C := clBlack else C := RGBToColor(110,110,110);
  Canvas.Brush.Color:=Color; Canvas.FillRect(ClientRect);
  Canvas.Brush.Color := clWhite; Canvas.Pen.Color := C;
  Canvas.Ellipse(1,1,Width-2,Height-2);
  if FDocument then begin
    Canvas.Rectangle(Width div 2-6,7,Width div 2+6,Height-7);
    Canvas.Line(Width div 2-3,12,Width div 2+3,12);
    Canvas.Line(Width div 2-3,16,Width div 2+3,16);
    Canvas.Line(Width div 2-3,20,Width div 2+3,20);
  end else begin
    Canvas.Font.Color := C; Canvas.Font.Name := 'Tahoma'; Canvas.Font.Size := 9;
    R := Rect(0,0,Width,Height);
    Canvas.TextRect(R,(Width-Canvas.TextWidth(Caption)) div 2,(Height-Canvas.TextHeight(Caption)) div 2,Caption);
  end;
  if Focused then begin R := Rect(5,5,Width-5,Height-5); Canvas.DrawFocusRect(R); end;
end;
procedure TCircleButton.KeyDown(var Key: Word; Shift: TShiftState);
begin inherited KeyDown(Key,Shift); if (Key=VK_SPACE) or (Key=VK_RETURN) then begin Click; Key:=0; end; end;

function LabelAt(Owner: TComponent; Parent: TWinControl; const Text: string;
  X,Y,W,H: Integer; Color: TColor = clBlack): TLabel;
begin
  Result := TLabel.Create(Owner); Result.Parent := Parent; Result.AutoSize := False;
  Result.SetBounds(X,Y,W,H); Result.Caption := Text; Result.WordWrap := True;
  Result.Font.Color := Color; Result.Transparent := True;
end;
function ButtonAt(Owner: TComponent; Parent: TWinControl; const Text: string;
  X,Y,W,H: Integer; Handler: TNotifyEvent): TButton;
begin
  Result := TButton.Create(Owner); Result.Parent := Parent; Result.Caption := Text;
  Result.SetBounds(X,Y,W,H); Result.OnClick := Handler;
end;

constructor TCommandCard.CreateForCard(Workspace: TWorkspaceForm; Data: TJSONObject);
var Category: TLabel; B: TButton; Badge: TCircleButton; Index: Integer; TextColor: TColor;
begin
  inherited Create(Workspace);
  FWorkspace := Workspace; FID := Data.Get('instance_id',''); Parent := Workspace.Surface;
  BevelOuter := bvNone; ParentBackground := False;
  Index := CategoryIndex(Data.Get('category','')); Color := CategoryColors[Index];
  TextColor := clBlack; if Index = 5 then TextColor := clWhite;
  Font.Name := 'Tahoma'; Font.Size := 9;
  SetBounds(TJSONObject(Data.Find('position')).Get('x',0),
    TJSONObject(Data.Find('position')).Get('y',0),CardWidth,CardHeight);
  Anchors := [akLeft,akTop];
  FHeader := TPanel.Create(Self); FHeader.Parent := Self; FHeader.BevelOuter := bvNone;
  FHeader.ParentBackground := False; FHeader.Color := Color; FHeader.SetBounds(0,0,CardWidth,28);
  FHeader.TabStop := True; FHeader.Cursor := crSizeAll;
  FHeader.Caption:=Data.Get('title',''); FHeader.Alignment:=taLeftJustify;
  FHeader.Font.Style:=[fsBold]; FHeader.Font.Color:=TextColor; FHeader.BorderWidth:=4;
  FHeader.Name:='CardHeader'; FHeader.OnMouseDown:=@DragDown;
  FHeader.OnMouseMove:=@DragMove; FHeader.OnMouseUp:=@DragUp;
  FHeader.OnKeyDown := @HeaderKey;
  B := ButtonAt(Self,FHeader,'×',CardWidth-28,2,24,24,@RemoveClick);
  B.Hint := 'Rimuovi card (con conferma)'; B.ShowHint := True;
  Category := LabelAt(Self,Self,UTF8String('DEMO · ')+CategoryNames[Index],12,32,CardWidth-24,18,TextColor);
  Category.Font.Size := 8;
  FCommand := TMemo.Create(Self); FCommand.Parent := Self;
  FCommand.SetBounds(12,54,CardWidth-24,56); FCommand.ScrollBars := ssBoth; FCommand.WordWrap := False;
  FCommand.Font.Name := 'Courier New'; FCommand.Font.Size := 9;
  FCommand.Color := clWhite; FCommand.Font.Color := clBlack;
  FCommand.Text := Data.Get('current_command',''); FCommand.OnChange := @CommandChanged;
  B := ButtonAt(Self,Self,'Esegui',12,116,90,26,nil); B.Enabled := False;
  B.Hint := 'Demo non eseguibile in M03; esecuzione prevista in M05.'; B.ShowHint := True;
  ButtonAt(Self,Self,'Copia',110,116,80,26,@CopyClick);
  LabelAt(Self,Self,Data.Get('description',''),12,148,CardWidth-24,50,TextColor).Font.Size := 8;
  LabelAt(Self,Self,'Terminale: '+Data.Get('terminal','')+'  |  Admin: '+BoolToStr(Data.Get('requires_admin',False),True),
    12,202,CardWidth-24,18,TextColor).Font.Size := 8;
  FStatus := LabelAt(Self,Self,'',12,222,CardWidth-24,22,TextColor); FStatus.Font.Style := [fsBold];
  Badge := TCircleButton.Create(Self); Badge.Parent := Self; Badge.SetBounds(12,248,28,28);
  Badge.Color:=Color;
  Badge.Caption := 'N'; Badge.Hint := 'Apri/chiudi note della card'; Badge.ShowHint := True;
  Badge.OnClick := @NotesClick;
  Badge := TCircleButton.Create(Self); Badge.Parent := Self; Badge.SetBounds(CardWidth-40,248,28,28);
  Badge.Color:=Color;
  Badge.Caption := 'v'; Badge.Hint := 'Apri/chiudi selezione esito manuale'; Badge.ShowHint := True;
  Badge.OnClick := @StatusClick;
  RefreshStatus;
end;
procedure TCommandCard.RefreshStatus;
begin FStatus.Caption := StatusNames[StatusIndex(FWorkspace.Model.FindCard(FID).Get('status',''))]; end;
procedure TCommandCard.CommandChanged(Sender: TObject);
begin if FWorkspace.FLoading then Exit; FWorkspace.Model.SetCommand(FID,FCommand.Text); FWorkspace.Changed; end;
procedure TCommandCard.CopyClick(Sender: TObject);
begin
  try Clipboard.AsText := FCommand.Text;
  except on E: Exception do MessageDlg('Copia non riuscita',E.Message,mtError,[mbOK],0); end;
end;
procedure TCommandCard.NotesClick(Sender: TObject); begin FWorkspace.ShowDetails(FID,True); end;
procedure TCommandCard.StatusClick(Sender: TObject); begin FWorkspace.ShowDetails(FID,False); end;
procedure TCommandCard.RemoveClick(Sender: TObject);
begin
  if MessageDlg('Rimuovi card','Rimuovere questa card? Puoi annullare l’ultima rimozione.',mtConfirmation,[mbYes,mbNo],0) <> mrYes then Exit;
  FWorkspace.Model.RemoveCard(FID); FWorkspace.HideInspector(nil);
  // La card corrente viene liberata dopo il ritorno dal click tramite callback asincrona.
  Application.QueueAsyncCall(@FWorkspace.RebuildAsync,0);
  FWorkspace.Changed;
end;
procedure TCommandCard.DragDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
begin if Button<>mbLeft then Exit; FHeader.SetFocus; FWorkspace.BeginDragCard(Self,X,Y); SetCaptureControl(FHeader); end;
procedure TCommandCard.DragMove(Sender: TObject; Shift: TShiftState; X,Y: Integer);
begin if FWorkspace.FDragging then FWorkspace.UpdateDragCard(X,Y); end;
procedure TCommandCard.DragUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
begin
  if (Button<>mbLeft) or not FWorkspace.FDragging then Exit;
  FWorkspace.UpdateDragCard(X,Y); FWorkspace.EndDragCard; SetCaptureControl(nil);
end;
procedure TCommandCard.HeaderKey(Sender: TObject; var Key: Word; Shift: TShiftState);
var X,Y: Integer;
begin
  X:=Left; Y:=Top;
  case Key of VK_LEFT:Dec(X,BoardGrid); VK_RIGHT:Inc(X,BoardGrid);
    VK_UP:Dec(Y,BoardGrid); VK_DOWN:Inc(Y,BoardGrid); else Exit; end;
  if FWorkspace.Model.MoveCard(FID,X,Y) then begin SetBounds(SnapBoard(X),SnapBoard(Y),CardWidth,CardHeight); FWorkspace.Changed; end;
  Key:=0;
end;

constructor TWorkspaceForm.CreateForJob(TheOwner: TComponent; Job: TJob);
var D: TJSONObject; LeftHeader, RightHeader, LeftBottom, RightBottom, GroupNotes, GroupHistory: TPanel;
  L: TLabel; B: TButton; ExportButton: TCircleButton; I: Integer;
begin
  inherited CreateNew(TheOwner); FLoading:=True; FJob:=Job;
  D:=Job.Document; try FModel:=TBoardModel.Create(D); finally D.Free; end;
  FCardControls:=TList.Create;
  Caption:=ApplicationName+UTF8String(' — Lavorazione ')+Job.Number; Position:=poScreenCenter; ShowInTaskBar:=stAlways;
  Font.Name:='Tahoma'; Font.Size:=9; Color:=RGBToColor(244,244,244);
  ClientWidth:=Min(1240,Screen.WorkAreaWidth-48); ClientHeight:=Min(960,Screen.WorkAreaHeight-80);
  Constraints.MinWidth:=800; Constraints.MinHeight:=520;
  FHeader:=TPanel.Create(Self); FHeader.Parent:=Self; FHeader.BevelOuter:=bvNone;
  FHeader.SetBounds(0,0,ClientWidth,128); FHeader.Align:=alTop;
  RightHeader:=TPanel.Create(Self); RightHeader.Parent:=FHeader; RightHeader.BevelOuter:=bvNone;
  RightHeader.SetBounds(ClientWidth-320,0,320,128); RightHeader.Align:=alRight;
  FClock:=LabelAt(Self,RightHeader,'',8,8,180,22); FClock.Font.Style:=[fsBold]; FClock.Font.Size:=12;
  LabelAt(Self,RightHeader,'Lavorazione: '+Job.Number,8,34,244,18);
  LabelAt(Self,RightHeader,Job.Device+'  |  '+Job.Family+' '+Job.Version,8,55,300,36);
  ExportButton:=TCircleButton.Create(Self); ExportButton.Parent:=RightHeader; ExportButton.SetBounds(280,5,32,32);
  ExportButton.DocumentIcon:=True; ExportButton.Caption:='TXT'; ExportButton.Enabled:=False;
  ExportButton.Hint:='Esportazione TXT prevista in M06'; ExportButton.ShowHint:=True;
  LabelAt(Self,RightHeader,'TXT · M06',264,38,52,14,clGray).Font.Size:=7;
  FSaveStatus:=LabelAt(Self,RightHeader,'Salvato',8,98,184,26);
  ButtonAt(Self,RightHeader,'Torna al menu',196,94,116,28,@ReturnClick);
  LeftHeader:=TPanel.Create(Self); LeftHeader.Parent:=FHeader; LeftHeader.BevelOuter:=bvNone;
  LeftHeader.SetBounds(0,0,ClientWidth-320,128); LeftHeader.Align:=alClient;
  LeftHeader.BorderSpacing.Left:=12; LeftHeader.BorderSpacing.Right:=12; LeftHeader.BorderSpacing.Top:=8;
  L:=TLabel.Create(Self); L.Parent:=LeftHeader; L.Caption:='Breve descrizione del problema'; L.AutoSize:=False; L.Height:=20; L.Align:=alTop;
  L.Name:='ProblemLabel';
  FDescription:=TEdit.Create(Self); FDescription.Parent:=LeftHeader; FDescription.Name:='WorkspaceDescription';
  FDescription.Text:=Job.Description; FDescription.Top:=20; FDescription.Align:=alTop; FDescription.OnChange:=@Edited;
  B:=TButton.Create(Self); B.Parent:=LeftHeader; B.Caption:='Cronologia e note generali';
  B.Top:=48; B.Height:=28; B.Align:=alTop; B.BorderSpacing.Top:=6; B.OnClick:=@GeneralClick;
  FGeneral:=TPanel.Create(Self); FGeneral.Parent:=LeftHeader; FGeneral.BevelOuter:=bvNone;
  FGeneral.Align:=alClient; FGeneral.Visible:=False; FGeneral.OnResize:=@GeneralResize;
  GroupNotes:=TPanel.Create(Self); GroupNotes.Parent:=FGeneral; GroupNotes.Name:='GeneralNotesGroup';
  GroupNotes.BevelOuter:=bvNone; GroupNotes.Align:=alLeft;
  L:=TLabel.Create(Self); L.Parent:=GroupNotes; L.Caption:='Note generali'; L.AutoSize:=False; L.Height:=20; L.Align:=alTop;
  FGeneralNotes:=TMemo.Create(Self); FGeneralNotes.Parent:=GroupNotes; FGeneralNotes.Name:='GeneralNotes';
  FGeneralNotes.Text:=Job.Notes; FGeneralNotes.Align:=alClient; FGeneralNotes.ScrollBars:=ssVertical; FGeneralNotes.OnChange:=@Edited;
  GroupHistory:=TPanel.Create(Self); GroupHistory.Parent:=FGeneral; GroupHistory.BevelOuter:=bvNone;
  GroupHistory.Align:=alClient; GroupHistory.BorderSpacing.Left:=8;
  L:=TLabel.Create(Self); L.Parent:=GroupHistory; L.Caption:='Cronologia (sola lettura)'; L.AutoSize:=False; L.Height:=20; L.Align:=alTop;
  FHistory:=TMemo.Create(Self); FHistory.Parent:=GroupHistory; FHistory.ReadOnly:=True;
  FHistory.Align:=alClient; FHistory.ScrollBars:=ssBoth; FHistory.WordWrap:=False; FHistory.Text:=FModel.HistoryText;

  FBottom:=TPanel.Create(Self); FBottom.Parent:=Self; FBottom.BevelOuter:=bvNone;
  FBottom.SetBounds(0,ClientHeight-164,ClientWidth,164); FBottom.Align:=alBottom; FBottom.OnResize:=@BottomResize;
  LeftBottom:=TPanel.Create(Self); LeftBottom.Parent:=FBottom; LeftBottom.Name:='ProceduresGroup';
  LeftBottom.BevelOuter:=bvNone; LeftBottom.Align:=alLeft; LeftBottom.BorderSpacing.Around:=8;
  L:=TLabel.Create(Self); L.Parent:=LeftBottom; L.Caption:='LAVORAZIONI STANDARD — solo DEMO'; L.AutoSize:=False; L.Height:=20; L.Align:=alTop;
  B:=TButton.Create(Self); B.Parent:=LeftBottom; B.Caption:='Importa'; B.Height:=28; B.Align:=alBottom; B.OnClick:=@ImportGroup;
  FProcedures:=TListBox.Create(Self); FProcedures.Parent:=LeftBottom; FProcedures.Align:=alClient;
  FProcedures.Items.Add('Procedura DEMO — sei categorie'); FProcedures.ItemIndex:=0;
  RightBottom:=TPanel.Create(Self); RightBottom.Parent:=FBottom; RightBottom.BevelOuter:=bvNone;
  RightBottom.Align:=alClient; RightBottom.BorderSpacing.Around:=8;
  L:=TLabel.Create(Self); L.Parent:=RightBottom; L.Caption:='RICERCA COMANDO — solo DEMO'; L.AutoSize:=False; L.Height:=20; L.Align:=alTop;
  FSearch:=TEdit.Create(Self); FSearch.Parent:=RightBottom; FSearch.Clear; FSearch.Top:=20; FSearch.Align:=alTop; FSearch.OnChange:=@SearchChanged;
  B:=TButton.Create(Self); B.Parent:=RightBottom; B.Caption:='Importa selezionata'; B.Align:=alBottom; B.Height:=28; B.OnClick:=@ImportOne;
  FResults:=TListBox.Create(Self); FResults.Parent:=RightBottom; FResults.Align:=alClient;
  FResults.Name:='DemoResults';
  FResults.Top:=50;

  FInspector:=TPanel.Create(Self); FInspector.Parent:=Self; FInspector.BevelOuter:=bvNone;
  FInspector.Width:=300; FInspector.Align:=alRight; FInspector.Visible:=False; FInspector.BorderSpacing.Around:=8;
  FInspectorTitle:=TLabel.Create(Self); FInspectorTitle.Parent:=FInspector; FInspectorTitle.AutoSize:=False;
  FInspectorTitle.Height:=48; FInspectorTitle.Align:=alTop; FInspectorTitle.WordWrap:=True;
  B:=TButton.Create(Self); B.Parent:=FInspector; B.Caption:='Chiudi dettagli card'; B.Align:=alBottom; B.Height:=28; B.OnClick:=@HideInspector;
  FStates:=TRadioGroup.Create(Self); FStates.Parent:=FInspector; FStates.Caption:='Esito manuale';
  FStates.Height:=140; FStates.Align:=alBottom; for I:=0 to 3 do FStates.Items.Add(StatusNames[I]);
  FStates.OnClick:=@StatesChanged;
  FIndividualNotes:=TMemo.Create(Self); FIndividualNotes.Parent:=FInspector;
  FIndividualNotes.Name:='IndividualNotes'; FIndividualNotes.Align:=alClient; FIndividualNotes.ScrollBars:=ssVertical;
  FIndividualNotes.OnChange:=@IndividualChanged;
  FSurface:=TScrollBox.Create(Self); FSurface.Parent:=Self; FSurface.Name:='WorkSurface';
  FSurface.Align:=alClient; FSurface.BorderSpacing.Around:=8; FSurface.AutoScroll:=True;
  FSurface.Color:=RGBToColor(250,250,250);
  FUndo:=ButtonAt(Self,LeftBottom,'Annulla ultima rimozione',0,0,180,28,@UndoClick);
  FUndo.Align:=alBottom; FUndo.Enabled:=FModel.CanUndo;
  FSaveTimer:=TTimer.Create(Self); FSaveTimer.Enabled:=False; FSaveTimer.Interval:=800; FSaveTimer.OnTimer:=@Autosave;
  FClockTimer:=TTimer.Create(Self); FClockTimer.Enabled:=False; FClockTimer.Interval:=1000; FClockTimer.OnTimer:=@ClockTick;
  ClockTick(nil); FClockTimer.Enabled:=True;
  OnCloseQuery:=@Closing;
  FLoading:=False; BottomResize(nil); GeneralResize(nil); SearchChanged(nil); RebuildCards;
end;
destructor TWorkspaceForm.Destroy;
begin
  FLoading:=True;
  Application.RemoveAsyncCalls(Self);
  if FSaveTimer<>nil then FSaveTimer.Enabled:=False;
  FCardControls.Free; FModel.Free; inherited Destroy;
end;
procedure TWorkspaceForm.RebuildAsync(Data: PtrInt);
begin RebuildCards; end;
procedure TWorkspaceForm.RebuildCards;
var I, X,Y: Integer;
begin
  X:=FSurface.HorzScrollBar.Position; Y:=FSurface.VertScrollBar.Position;
  FLoading:=True; FSurface.DisableAlign;
  try
    for I:=FCardControls.Count-1 downto 0 do TObject(FCardControls[I]).Free;
    FCardControls.Clear;
    for I:=0 to FModel.Count-1 do FCardControls.Add(TCommandCard.CreateForCard(Self,FModel.Card(I)));
  finally FSurface.EnableAlign; FLoading:=False; end;
  FSurface.HorzScrollBar.Position:=X; FSurface.VertScrollBar.Position:=Y;
  FUndo.Enabled:=FModel.CanUndo;
end;
procedure TWorkspaceForm.Edited(Sender: TObject);
begin
  if FLoading then Exit;
  if Sender=FDescription then FModel.SetJobText('description',FDescription.Text)
  else FModel.SetJobText('notes',FGeneralNotes.Text);
  Changed;
end;
procedure TWorkspaceForm.Changed;
begin
  if FLoading then Exit;
  if FModel.Dirty then begin FSaveStatus.Caption:='Modifiche da salvare'; FSaveTimer.Enabled:=False; FSaveTimer.Enabled:=True; end;
  FUndo.Enabled:=FModel.CanUndo;
end;
function TWorkspaceForm.SavePending: Boolean;
var D: TJSONObject;
begin
  Result:=True; FSaveTimer.Enabled:=False;
  if not FModel.Dirty then Exit;
  try
    D:=FModel.Document;
    try FJob.SaveDocument(D); finally D.Free; end;
    FModel.Saved; FSaveStatus.Caption:='Salvato'; FHistory.Text:=FModel.HistoryText;
  except on E: Exception do begin
    Result:=False; FSaveStatus.Caption:='Non salvato: modifiche conservate';
    MessageDlg('Salvataggio non riuscito',E.Message+LineEnding+
      'Le modifiche restano nel banco. Correggere il problema e riprovare a tornare al menu o chiudere.',mtError,[mbOK],0);
  end; end;
end;
procedure TWorkspaceForm.Autosave(Sender: TObject); begin if not FDragging then SavePending; end;
procedure TWorkspaceForm.ClockTick(Sender: TObject); begin FClock.Caption:=FormatDateTime('hh:nn:ss',Now); end;
procedure TWorkspaceForm.Closing(Sender: TObject; var CanClose: Boolean);
begin CanClose:=SavePending; if not CanClose then FReturnToMenu:=False; end;
procedure TWorkspaceForm.ReturnClick(Sender: TObject); begin FReturnToMenu:=True; Close; end;
procedure TWorkspaceForm.GeneralClick(Sender: TObject);
begin FGeneral.Visible:=not FGeneral.Visible; if FGeneral.Visible then FHeader.Height:=288 else FHeader.Height:=128; end;
procedure TWorkspaceForm.GeneralResize(Sender: TObject);
var P: TPanel;
begin P:=TPanel(FindComponent('GeneralNotesGroup')); if P<>nil then P.Width:=FGeneral.ClientWidth div 2; end;
procedure TWorkspaceForm.BottomResize(Sender: TObject);
var P: TPanel;
begin P:=TPanel(FindComponent('ProceduresGroup')); if P<>nil then P.Width:=FBottom.ClientWidth div 2-16; end;
procedure TWorkspaceForm.SearchChanged(Sender: TObject);
var I: Integer; C: TJSONObject; Title: string;
begin
  FResults.Items.Clear;
  for I:=0 to DemoCount-1 do begin
    C:=DemoCard(I);
    try Title:=C.Get('title',''); finally C.Free; end;
    if (FSearch.Text='') or (Pos(UTF8LowerCase(FSearch.Text),UTF8LowerCase(Title+' '+CategoryNames[I]))>0) then
      FResults.Items.AddObject(Title,TObject(PtrInt(I)));
  end;
  if FResults.Items.Count>0 then FResults.ItemIndex:=0;
end;
procedure TWorkspaceForm.ImportIndices(const Indices: array of Integer; AsProcedure: Boolean);
var I: Integer; Duplicate: Boolean;
begin
  Duplicate:=False;
  for I:=0 to High(Indices) do Duplicate:=Duplicate or FModel.HasCommand('demo-'+CategoryIDs[Indices[I]]);
  if Duplicate and (MessageDlg('Card duplicata','Sono già presenti card dello stesso comando. Importare altre istanze indipendenti?',
    mtConfirmation,[mbYes,mbNo],0)<>mrYes) then Exit;
  try FModel.ImportDemo(Indices,True,AsProcedure); RebuildCards; Changed;
  except on E: Exception do MessageDlg('Importazione non riuscita',E.Message,mtError,[mbOK],0); end;
end;
procedure TWorkspaceForm.ImportOne(Sender: TObject);
begin if FResults.ItemIndex>=0 then ImportIndices([PtrInt(FResults.Items.Objects[FResults.ItemIndex])],False); end;
procedure TWorkspaceForm.ImportGroup(Sender: TObject);
begin if FProcedures.ItemIndex>=0 then ImportIndices([0,1,2,3,4,5],True); end;
procedure TWorkspaceForm.UndoClick(Sender: TObject);
begin
  try FModel.UndoRemoval; RebuildCards; Changed;
  except on E: Exception do MessageDlg('Annullamento non riuscito',E.Message,mtError,[mbOK],0); end;
end;
procedure TWorkspaceForm.ShowDetails(const ID: string; Notes: Boolean);
var C: TJSONObject;
begin
  FLoading:=True;
  try
    if FSelectedID<>ID then begin FIndividualNotes.Visible:=False; FStates.Visible:=False; end;
    FSelectedID:=ID; C:=FModel.FindCard(ID); FInspectorTitle.Caption:=C.Get('title','')+LineEnding+'Dettagli della card selezionata';
    FIndividualNotes.Text:=C.Get('notes',''); FStates.ItemIndex:=StatusIndex(C.Get('status',''));
    if Notes then FIndividualNotes.Visible:=not FIndividualNotes.Visible else FStates.Visible:=not FStates.Visible;
    FInspector.Visible:=FIndividualNotes.Visible or FStates.Visible;
  finally FLoading:=False; end;
end;
procedure TWorkspaceForm.HideInspector(Sender: TObject);
begin FInspector.Visible:=False; FIndividualNotes.Visible:=False; FStates.Visible:=False; FSelectedID:=''; end;
procedure TWorkspaceForm.IndividualChanged(Sender: TObject);
begin if FLoading or (FSelectedID='') then Exit; FModel.SetNotes(FSelectedID,FIndividualNotes.Text); Changed; end;
procedure TWorkspaceForm.StatesChanged(Sender: TObject);
var I: Integer;
begin
  if FLoading or (FSelectedID='') or (FStates.ItemIndex<0) then Exit;
  FModel.SetStatus(FSelectedID,StatusIDs[FStates.ItemIndex]);
  for I:=0 to FCardControls.Count-1 do TCommandCard(FCardControls[I]).RefreshStatus;
  Changed;
end;
procedure TWorkspaceForm.BeginDragCard(Card: TCommandCard; X,Y: Integer);
begin
  FDragging:=True; FSaveTimer.Enabled:=False; FDragCard:=Card; FDragStart:=Point(X,Y);
  FSaveStatus.Caption:='Trascinamento: rilascio su griglia';
  FOldX:=Card.Left; FOldY:=Card.Top; FDropX:=FOldX; FDropY:=FOldY;
end;
procedure TWorkspaceForm.UpdateDragCard(X,Y: Integer);
begin
  if not FDragging then Exit;
  // X/Y sono relativi all'intestazione catturata: includono già il movimento del viewport.
  FDropX:=SnapBoard(FOldX+X-FDragStart.X);
  FDropY:=SnapBoard(FOldY+Y-FDragStart.Y);
end;
procedure TWorkspaceForm.EndDragCard;
begin
  if not FDragging then Exit;
  try
    if FModel.MoveCard(FDragCard.InstanceID,FDropX,FDropY) then
      FDragCard.SetBounds(FDropX,FDropY,CardWidth,CardHeight)
    else FSaveStatus.Caption:='Posizione occupata: card invariata';
  finally FDragging:=False; end;
  Changed;
end;
end.
