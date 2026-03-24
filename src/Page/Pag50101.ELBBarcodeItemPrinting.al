page 50101 "ELB Barcode Item Printing"
{
    ApplicationArea = All;
    Caption = 'ELB Barcode Item Printing';
    PageType = Card;
    SourceTable = "ELB Item Label Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                group(LeftGroup)
                {
                    ShowCaption = false;
                    field(BarcodeSymbology; BarcodeSymbology)
                    {
                        Caption = 'Barcode Format';
                        ApplicationArea = All;
                    }

                    field("Item No."; Rec."Item No.")
                    {
                        ToolTip = 'Specifies the value of the Item No. field.';
                        ApplicationArea = All;
                    }
                    field(Description; Rec."Description 1")
                    {
                        ToolTip = 'Specifies the value of the Description field.';
                        ApplicationArea = All;
                    }
                    field("Unit of Measure"; Rec."Unit of Measure")
                    {
                        ToolTip = 'Specifies the value of the Unit of Measure field.';
                        ApplicationArea = All;
                    }
                }
                group(RightGroup)
                {
                    ShowCaption = false;
                    field(Type; Rec."Reference Type")
                    {
                        ToolTip = 'Specifies the value of the Ptint Type field.';
                        ApplicationArea = All;
                    }
                    field("No."; Rec."Reference No.")
                    {
                        ToolTip = 'Specifies the value of the No. field.';
                        ApplicationArea = All;
                    }
                    field("Label 1"; Rec."Label 1")
                    {
                        Caption = 'Barcode';
                        ToolTip = 'Specifies the value of the Label 1 field.';
                        ApplicationArea = All;
                        Editable = Rec."Reference Type" = Rec."Reference Type"::Custom;
                    }
                    field("No. Of Copies"; Rec."No. Of Copies")
                    {
                        ToolTip = 'Specifies the value of the No. Of Copies field.';
                        ApplicationArea = All;
                    }
                    field("Label Size"; Rec."Label Size")
                    {
                        ToolTip = 'Specifies the value of the Label Size field.';
                        ApplicationArea = All;
                    }
                }
            }
            part(PrintingLines; "ELB Barcode Item Printing Line")
            {
                Caption = 'Printed Lines';
                UpdatePropagation = Both;
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Print)
            {
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                var
                    ReportELBPrintItemBarcode: Report "ELB Print Item Barcode";
                    DesigntimeReportSelection: Codeunit "Design-time Report Selection";
                    ListOfLayout: List of [Text];
                    Layout: Text[20];
                begin
                    if Rec."Label 1" = '' then
                        Error('Barcode must not be empty!');

                    CurrPage.Update(true);
                    ReportELBPrintItemBarcode.SetGlobals(Rec."Label 1",
                                                         Rec."No. Of Copies",
                                                         Rec."Description 1",
                                                         Rec."Item No.",
                                                         Rec."Unit of Measure");
                    ReportELBPrintItemBarcode.SetSourceDocument(DocumentNo, DocumentDesc);
                    ReportELBPrintItemBarcode.SetLabelFormat(BarcodeSymbology, Rec."Label Size");

                    ListOfLayout := Rec."Label Size".Names;
                    Layout := ListOfLayout.Get(Rec."Label Size".AsInteger() + 1);

                    DesigntimeReportSelection.SetSelectedLayout(Layout);
                    ReportELBPrintItemBarcode.RunModal();

                    if not ReportELBPrintItemBarcode.CheckPrinted() then
                        exit;

                    CurrPage.PrintingLines.Page.AddNewRecord(Rec);
                    CurrPage.Update(false);
                    Rec."Label 1" := '';
                end;
            }

            action(PrintAll)
            {
                Caption = 'Print All';
                Image = PrintDocument;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                Visible = PrintAllVisible;

                trigger OnAction()
                var
                    ELBItemLabelBuffer: Record "ELB Item Label Buffer";
                    ReportELBPrintItemBarcode: Report "ELB Print Item Barcode";
                    DesigntimeReportSelection: Codeunit "Design-time Report Selection";
                    ListOfLayout: List of [Text];
                    Layout: Text[20];
                begin
                    CurrPage.PrintingLines.Page.GetAllRecords(ELBItemLabelBuffer);
                    if not ELBItemLabelBuffer.FindSet() then exit;

                    repeat
                        ReportELBPrintItemBarcode.SetGlobals(ELBItemLabelBuffer."Label 1",
                                                             ELBItemLabelBuffer."No. Of Copies",
                                                             ELBItemLabelBuffer."Description 1",
                                                             ELBItemLabelBuffer."Item No.",
                                                             ELBItemLabelBuffer."Unit of Measure");
                    until ELBItemLabelBuffer.Next() = 0;

                    ReportELBPrintItemBarcode.SetSourceDocument(DocumentNo, DocumentDesc);
                    ReportELBPrintItemBarcode.SetLabelFormat(BarcodeSymbology, Rec."Label Size");

                    ListOfLayout := Rec."Label Size".Names;
                    Layout := ListOfLayout.Get(Rec."Label Size".AsInteger() + 1);

                    DesigntimeReportSelection.SetSelectedLayout(Layout);
                    ReportELBPrintItemBarcode.RunModal();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        BarcodeSymbology := BarcodeSymbology::"UPC-A";
        Rec."Reference Type" := Rec."Reference Type"::CustomerPriceGroup;
        Rec."No. Of Copies" := 1;
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    var
        ELBItemLabelBuffer: Record "ELB Item Label Buffer";
    begin
        CurrPage.PrintingLines.Page.GetSelectedRecord(ELBItemLabelBuffer);
        if ELBItemLabelBuffer."Entry No." = 0 then
            exit;

        Rec := ELBItemLabelBuffer;
        Rec."Entry No." := 0;
        Rec.Modify();
    end;

    procedure AddNewPrintedLine(ELBItemLabelBuffer: Record "ELB Item Label Buffer")
    begin
        CurrPage.PrintingLines.Page.AddNewRecord(ELBItemLabelBuffer);
    end;

    procedure SetPrintAllVisible()
    begin
        PrintAllVisible := true;
    end;

    procedure SetSourceDocument(_DocumentNo: Code[20]; _DocumentDesc: Text[100])
    begin
        DocumentNo := _DocumentNo;
        DocumentDesc := _DocumentDesc;
    end;

    procedure SetLabelSize(LabelSize: Enum "ELB Label Size")
    begin
        Rec."Label Size" := LabelSize;
    end;

    var
        BarcodeSymbology: Enum "Barcode Symbology";
        PrintAllVisible: Boolean;
        DocumentNo: Code[20];
        DocumentDesc: Text[100];
}
