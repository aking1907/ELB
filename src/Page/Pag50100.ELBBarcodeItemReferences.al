page 50100 "ELB Barcode Item References"
{
    ApplicationArea = All;
    Caption = 'ELB Barcode Item References';
    PageType = List;
    SourceTable = "ELB Barcode Item Reference";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Item No."; Rec."Item No.")
                {
                    ToolTip = 'Specifies the value of the Item No. field.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ToolTip = 'Specifies the value of the Blocked field.';
                    DrillDown = false;
                    Lookup = false;
                    Editable = false;
                }
                field("Purchasing Blocked"; Rec."Purchasing Blocked")
                {
                    ToolTip = 'Specifies the value of the Purchasing Blocked field.';
                    DrillDown = false;
                    Lookup = false;
                    Editable = false;
                }
                field("Sales Blocked"; Rec."Sales Blocked")
                {
                    ToolTip = 'Specifies the value of the Sales Blocked field.';
                    DrillDown = false;
                    Lookup = false;
                    Editable = false;
                }
                field("Variant Code"; Rec."Variant Code")
                {
                    ToolTip = 'Specifies the value of the Variant Code field.';
                    Visible = false;
                }
                field("Unit of Measure"; Rec."Unit of Measure Code")
                {
                    ToolTip = 'Specifies the value of the Unit of Measure field.';
                }
                field("Reference Type"; Rec."Reference Type")
                {
                    ToolTip = 'Specifies the value of the Reference Type field.';
                }
                field("Reference Type No."; Rec."Reference Type No.")
                {
                    ToolTip = 'Specifies the value of the Reference Type No. field.';
                }
                field("Reference No."; Rec."Reference No.")
                {
                    ToolTip = 'Specifies the value of the Reference No. field.';
                }
                field(Print; Rec.Print)
                {
                    ToolTip = 'Specifies the value of the Print field.';
                }
                field("Part No."; Rec."Part No.")
                {
                    ToolTip = 'Specifies the value of the Part No. field.';
                }
                field("Starting Date"; Rec."Starting Date")
                {
                    ToolTip = 'Specifies the value of the Starting Date field.';
                }
                field("Ending Date"; Rec."Ending Date")
                {
                    ToolTip = 'Specifies the value of the Ending Date field.';
                }
                field("Customer Price Group Desc."; Rec."Customer Price Group Desc.")
                {
                    ToolTip = 'Specifies the value of the Customer Price Group Desc. field.';
                    DrillDown = false;
                    Lookup = false;
                    Editable = false;
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ToolTip = 'Specifies the value of the Customer Name field.';
                    DrillDown = false;
                    Lookup = false;
                    Editable = false;
                    Visible = false;
                }
            }
        }
    }
    actions
    {
        area(processing)
        {
            group("Validate")
            {
                Caption = 'Validate';
                action(Accept)
                {
                    Image = Approve;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;
                    PromotedOnly = true;
                    ApplicationArea = All;
                    ToolTip = 'Accept the selected address as valid';

                    trigger OnAction()
                    var
                        SalesLine: Record "Sales Line";
                    begin
                        SalesLine.SetRange("Document No.", 'S-ORD101010');
                        SalesLine.FindLast();
                        SalesLine.ELBSalesLineUpdateReference();


                        Message('Barcode: %1', SalesLine."Item Reference No.");
                    end;
                }
            }
        }
    }
}
