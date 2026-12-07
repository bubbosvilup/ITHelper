unit fm_menu;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, Forms, Controls, StdCtrls, ExtCtrls;

type
  TMainMenuForm = class(TForm)
  private
    procedure NewClick(Sender: TObject);
    procedure LoadClick(Sender: TObject);
    procedure ExitClick(Sender: TObject);
  public
    constructor Create(TheOwner: TComponent); override;
  end;

var
  MainMenuForm: TMainMenuForm;

implementation

uses LazUTF8, Graphics, Dialogs, fm_identity;

constructor TMainMenuForm.Create(TheOwner: TComponent);
var
  TitleLabel, IdentityLabel: TLabel;
  Actions, Footer: TPanel;
  NewButton, LoadButton, ExitButton: TButton;
begin
  inherited CreateNew(TheOwner);
  Caption := ApplicationName;
  Position := poScreenCenter;
  WindowState := wsNormal;
  ClientWidth := 400;
  ClientHeight := 520;
  Constraints.MinWidth := 320;
  Constraints.MinHeight := 360;
  Font.Name := 'Tahoma';
  Font.Size := 10;
  Color := clBtnFace;

  TitleLabel := TLabel.Create(Self);
  TitleLabel.Parent := Self;
  TitleLabel.AutoSize := False;
  TitleLabel.Align := alTop;
  TitleLabel.Height := 88;
  TitleLabel.Alignment := taCenter;
  TitleLabel.Layout := tlCenter;
  TitleLabel.Caption := UTF8UpperCase(ApplicationName);
  TitleLabel.Font.Size := 18;
  TitleLabel.Font.Style := [fsBold];

  Actions := TPanel.Create(Self);
  Actions.Parent := Self;
  Actions.BevelOuter := bvNone;
  Actions.SetBounds(0, TitleLabel.Height, ClientWidth, 156);
  Actions.Align := alTop;
  Actions.TabOrder := 0;

  NewButton := TButton.Create(Self);
  NewButton.Parent := Actions;
  NewButton.Caption := 'NUOVA';
  NewButton.SetBounds((Actions.ClientWidth - 220) div 2, 12, 220, 48);
  NewButton.Anchors := [];
  NewButton.TabOrder := 0;
  NewButton.OnClick := @NewClick;

  LoadButton := TButton.Create(Self);
  LoadButton.Parent := Actions;
  LoadButton.Caption := 'CARICA';
  LoadButton.SetBounds(NewButton.Left, 80, 220, 48);
  LoadButton.Anchors := [];
  LoadButton.TabOrder := 1;
  LoadButton.OnClick := @LoadClick;

  Footer := TPanel.Create(Self);
  Footer.Parent := Self;
  Footer.BevelOuter := bvNone;
  Footer.Height := 44;
  Footer.BorderSpacing.Left := 16;
  Footer.BorderSpacing.Right := 16;
  Footer.BorderSpacing.Bottom := 12;
  Footer.Align := alBottom;
  Footer.TabOrder := 1;

  IdentityLabel := TLabel.Create(Self);
  IdentityLabel.Parent := Footer;
  IdentityLabel.AutoSize := True;
  IdentityLabel.Caption := ApplicationVersion + '  |  ' + ApplicationAuthor;
  IdentityLabel.SetBounds(0, 20, IdentityLabel.Width, IdentityLabel.Height);
  IdentityLabel.Anchors := [akLeft, akBottom];

  ExitButton := TButton.Create(Self);
  ExitButton.Parent := Footer;
  ExitButton.Caption := 'EXIT';
  ExitButton.SetBounds(Footer.ClientWidth - 80, 12, 80, 32);
  ExitButton.Anchors := [akRight, akBottom];
  ExitButton.TabOrder := 0;
  ExitButton.OnClick := @ExitClick;
  ActiveControl := NewButton;
end;

procedure TMainMenuForm.NewClick(Sender: TObject);
begin
  MessageDlg(ApplicationName, 'Nuova lavorazione: funzionalità prevista in M02.',
    mtInformation, [mbOK], 0);
end;

procedure TMainMenuForm.LoadClick(Sender: TObject);
begin
  MessageDlg(ApplicationName, 'Carica lavorazione: selezione prevista in M02.',
    mtInformation, [mbOK], 0);
end;

procedure TMainMenuForm.ExitClick(Sender: TObject);
begin
  Close;
end;

end.
