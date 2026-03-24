page 50103 "ELB Sales Analysis"
{
    ApplicationArea = All;
    Caption = 'ELB Sales Analysis';
    PageType = List;
    SourceTable = "ELB Sales Analysis Line";
    SourceTableView = order(descending);
    UsageCategory = Lists;
    // Editable = false;
    // InsertAllowed = false;
    // ModifyAllowed = false;
    // DeleteAllowed = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the value of the Entry No. field.';
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ToolTip = 'Specifies the value of the Entry Type field.';
                }
                field("Order No."; Rec."Order No.")
                {
                    ToolTip = 'Specifies the value of the Order No. field.';
                }
                field("Order Line No."; Rec."Order Line No.")
                {
                    ToolTip = 'Specifies the value of the Order Line No. field.';
                    Visible = false;
                }
                field("Item No."; Rec."Item No.")
                {
                    ToolTip = 'Specifies the value of the Item No. field.';
                }
                field("Item Description"; Rec."Item Description")
                {
                    ToolTip = 'Specifies the value of the Item Description field.';
                }
                field("Invoice No."; Rec."Invoice No.")
                {
                    ToolTip = 'Specifies the value of the Invoice No. field.';
                }
                field("Invoice Line No."; Rec."Invoice Line No.")
                {
                    ToolTip = 'Specifies the value of the Invoice Line No. field.';
                    Visible = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ToolTip = 'Specifies the value of the Quantity field.';
                }
                field("Original Quantity"; Rec."Original Quantity")
                {
                    ToolTip = 'Specifies the value of the Original Quantity field.';
                }
                field("Calc. Quantity"; Rec."Calc. Quantity")
                {
                    ToolTip = 'Specifies the value of the Calc. Quantity field.';
                }
                field("Source No."; Rec."Source No.")
                {
                    ToolTip = 'Specifies the value of the Source No. field.';
                }
                field("Source Name"; Rec."Source Name")
                {
                    ToolTip = 'Specifies the value of the Source Name field.';
                }
                field("Source City"; Rec."Source City")
                {
                    ToolTip = 'Specifies the value of the City field.';
                }
                field("Source State"; Rec."Source State")
                {
                    ToolTip = 'Specifies the value of the State field.';
                }
                field(Cost; Rec.Cost)
                {
                    ToolTip = 'Specifies the value of the Cost field.';
                }
                field(Price; Rec.Price)
                {
                    ToolTip = 'Specifies the value of the Price field.';
                }
                field("Gross Profit"; Rec."Gross Profit")
                {
                    ToolTip = 'Specifies the value of the Gross Profit field.';
                }
                field(Margin; Rec.Margin)
                {
                    ToolTip = 'Specifies the value of the Margin field.';
                    DecimalPlaces = 2 : 2;
                }
                field("Retail Price"; Rec."Retail Price")
                {
                    ToolTip = 'Specifies the value of the Retail Price field.';
                }
                field("Sales Amount (Actual)"; Rec."Sales Amount (Actual)")
                {
                    ToolTip = 'Specifies the value of the Sales Amount (Actual) field.';
                }
                field("Cost Amount (Actual)"; Rec."Cost Amount (Actual)")
                {
                    ToolTip = 'Specifies the value of the Cost Amount (Actual) field.';
                }
                field("Dimension Set ID"; Rec."Dimension Set ID")
                {
                    ToolTip = 'Specifies the value of the Dimension Set ID field.';
                    Visible = false;
                }
                field("Dimension 1 Code"; Rec."Dimension 1 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 1 Code field.';
                    Visible = Dim1Visible;
                }
                field("Dimension 2 Code"; Rec."Dimension 2 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 2 Code field.';
                    Visible = Dim2Visible;
                }
                field("Dimension 3 Code"; Rec."Dimension 3 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 3 Code field.';
                    Visible = Dim3Visible;
                }
                field("Dimension 4 Code"; Rec."Dimension 4 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 4 Code field.';
                    Visible = Dim4Visible;
                }
                field("Dimension 5 Code"; Rec."Dimension 5 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 5 Code field.';
                    Visible = Dim5Visible;
                }
                field("Dimension 6 Code"; Rec."Dimension 6 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 6 Code field.';
                    Visible = Dim6Visible;
                }
                field("Dimension 7 Code"; Rec."Dimension 7 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 7 Code field.';
                    Visible = Dim7Visible;
                }
                field("Dimension 8 Code"; Rec."Dimension 8 Code")
                {
                    ToolTip = 'Specifies the value of the Dimension 8 Code field.';
                    Visible = Dim8Visible;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the value of the Posting Date field.';
                }
                field("Document Date"; Rec."Document Date")
                {
                    ToolTip = 'Specifies the value of the Document Date field.';
                }
                field("Order Date"; Rec."Order Date")
                {
                    ToolTip = 'Specifies the value of the Order Date field.';
                }
                field("Reference No."; Rec."Reference No.")
                {
                    Caption = 'UPC Code';
                    ToolTip = 'Specifies the value of the Order Date field.';
                }
                field("Item Ledger Entry No."; Rec."Item Ledger Entry No.")
                {
                    ToolTip = 'Specifies the value of the Item Ledger Entry No. field.';
                }
                field(Type; Rec.Type)
                {
                    ToolTip = 'Specifies the value of the Type field.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ELBRefreshRecords)
            {
                Caption = 'Recalculate Profit';
                Image = RefreshLines;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                ApplicationArea = All;

                trigger OnAction()
                var
                    SalesAnalysisLine: Record "ELB Sales Analysis Line";
                begin
                    if Rec.GetFilters = '' then
                        Rec.RecalculateProfit()
                    else begin
                        SalesAnalysisLine.CopyFilters(Rec);
                        SalesAnalysisLine.RecalculateProfitByRecordFilters();
                    end;

                    CurrPage.Update(false);
                end;
            }
            group(ELBManualProcessing)
            {
                Caption = 'Process';
                action(ELBDeleteRecords)
                {
                    Caption = 'Delete Records';
                    Image = DeleteRow;
                    ApplicationArea = All;
                    Visible = false;

                    trigger OnAction()
                    var
                        SalesAnalysisLine: Record "ELB Sales Analysis Line";
                        PageDeleteRecords: Page "ELB Delete Records";
                    begin
                        PageDeleteRecords.SetFromEntryNo(Rec."Entry No.");
                        PageDeleteRecords.SetToEntryNo(Rec."Entry No.");

                        if PageDeleteRecords.RunModal() <> Action::Yes then
                            exit;

                        SalesAnalysisLine.SetRange("Entry No.", PageDeleteRecords.GetFromEntryNo(), PageDeleteRecords.GetToEntryNo());
                        if not SalesAnalysisLine.IsEmpty then
                            SalesAnalysisLine.DeleteAll();

                        CurrPage.Update(false);
                    end;
                }
                action(ELBImportSalesEntries)
                {
                    Caption = 'Import Sales Entries';
                    Image = Sales;
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        Report.RunModal(Report::"ELB Import Historical Sales");
                    end;
                }
                action(ELBImportPurchaseEntries)
                {
                    Caption = 'Import Purchase Entries';
                    Image = Purchase;
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        Report.RunModal(Report::"ELB Import Historical Purchase");
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        GenLedgerSetup: Record "General Ledger Setup";
    begin
        GenLedgerSetup.Get();
        Dim1Visible := (GenLedgerSetup."Shortcut Dimension 1 Code" <> '');
        Dim2Visible := (GenLedgerSetup."Shortcut Dimension 2 Code" <> '');
        Dim3Visible := (GenLedgerSetup."Shortcut Dimension 3 Code" <> '');
        Dim4Visible := (GenLedgerSetup."Shortcut Dimension 4 Code" <> '');
        Dim5Visible := (GenLedgerSetup."Shortcut Dimension 5 Code" <> '');
        Dim6Visible := (GenLedgerSetup."Shortcut Dimension 6 Code" <> '');
        Dim7Visible := (GenLedgerSetup."Shortcut Dimension 7 Code" <> '');
        Dim8Visible := (GenLedgerSetup."Shortcut Dimension 8 Code" <> '');
    end;

    var
        Dim1Visible: Boolean;
        Dim2Visible: Boolean;
        Dim3Visible: Boolean;
        Dim4Visible: Boolean;
        Dim5Visible: Boolean;
        Dim6Visible: Boolean;
        Dim7Visible: Boolean;
        Dim8Visible: Boolean;
}
