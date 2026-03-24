report 50101 "ELB Print Item Barcode"
{
    ApplicationArea = All;
    Caption = 'ELB Print Item Barcode';
    UsageCategory = ReportsAndAnalysis;
    DefaultRenderingLayout = Label1375X0675;
    // DefaultLayout = RDLC;
    // RDLCLayout = './src/Report/RDLC/Rep50101.ELBPrintItemBarcode.rdlc';


    dataset
    {
        dataitem(ELBItemLabelBuffer; "ELB Item Label Buffer")
        {
            column(Label1; "Label 1") { }
            column(Label2; "Label 2") { }
            column(Label3; "Label 3") { }
            column(ReferenceNo; DocumentNo) { }
            column(ReferenceDesc; DocumentDesc) { }
            column(Description1; "Description 1") { }
            column(Description2; "Description 2") { }
            column(Description3; "Description 3") { }
            column(PrintHeader; PrintHeader) { }
            column(PackSize; "Pack Size") { }

            trigger OnAfterGetRecord()
            var
                BarcodeFontProvider: Interface "Barcode Font Provider";

            begin
                BarcodeFontProvider := Enum::"Barcode Font Provider"::IDAutomation1D;

                //convert Label 1
                if "Label 1" <> '' then begin
                    BarcodeFontProvider.ValidateInput("Label 1", GlobalBarcodeSymbology);
                    "Label 1" := BarcodeFontProvider.EncodeFont("Label 1", GlobalBarcodeSymbology);
                end;

                //convert Label 2
                if "Label 2" <> '' then begin
                    BarcodeFontProvider.ValidateInput("Label 2", GlobalBarcodeSymbology);
                    "Label 2" := BarcodeFontProvider.EncodeFont("Label 2", GlobalBarcodeSymbology);
                end;

                //convert Label 3
                if "Label 3" <> '' then begin
                    BarcodeFontProvider.ValidateInput("Label 3", GlobalBarcodeSymbology);
                    "Label 3" := BarcodeFontProvider.EncodeFont("Label 3", GlobalBarcodeSymbology);
                end;
            end;
        }
    }
    rendering
    {
        layout(Label1375X0675)
        {
            Type = RDLC;
            LayoutFile = './src/Report/RDLC/Rep50101.ELBPrintItemBarcode.rdlc';
            Caption = 'Label1375X0675';
            Summary = 'Label 1.375 X 0.675 inch';
        }
        layout(Label4x6)
        {
            Type = RDLC;
            LayoutFile = './src/Report/RDLC/Rep50101.ELBPrintItemBarcode_4x6_inch.rdlc';
            Caption = 'Label4x6';
            Summary = 'Label 4 x 6 inch';
        }
    }


    trigger OnPreReport()
    var
        i, j, k, row : Integer;
        TotalLabels: Integer;
    begin
        GllobalELBItemLabelBuffer.Reset();
        GllobalELBItemLabelBuffer.CalcSums("No. Of Copies");
        TotalLabels := GllobalELBItemLabelBuffer."No. Of Copies";

        j := 1;
        if GllobalELBItemLabelBuffer.FindSet() then
            repeat
                if GlobalLabelSize = GlobalLabelSize::Label1375X0675 then begin
                    for i := 1 to GllobalELBItemLabelBuffer."No. Of Copies" do begin
                        k += 1;

                        if j = 1 then begin
                            ELBItemLabelBuffer."Label 1" := GllobalELBItemLabelBuffer."Label 1";
                            ELBItemLabelBuffer."Description 1" := CopyStr(GllobalELBItemLabelBuffer."Description 1", 1, 24);
                        end else
                            if j = 2 then begin
                                ELBItemLabelBuffer."Label 2" := GllobalELBItemLabelBuffer."Label 1";
                                ELBItemLabelBuffer."Description 2" := CopyStr(GllobalELBItemLabelBuffer."Description 1", 1, 24);
                            end
                            else begin
                                ELBItemLabelBuffer."Label 3" := GllobalELBItemLabelBuffer."Label 1";
                                ELBItemLabelBuffer."Description 3" := CopyStr(GllobalELBItemLabelBuffer."Description 1", 1, 24);
                            end;

                        j += 1;
                        if j > 3 then begin
                            j := 1;
                            ELBItemLabelBuffer."Entry No." := row;//k + i;
                            ELBItemLabelBuffer.Insert();
                            row += 1;

                            Clear(ELBItemLabelBuffer);
                        end else
                            if k = TotalLabels then begin
                                ELBItemLabelBuffer."Entry No." := row;//i;
                                ELBItemLabelBuffer.Insert();
                                row += 1;
                            end;
                    end;
                end else if GlobalLabelSize = GlobalLabelSize::Label4x6 then begin
                    for i := 1 to GllobalELBItemLabelBuffer."No. Of Copies" do begin
                        row += 1;
                        ELBItemLabelBuffer."Entry No." := row;
                        ELBItemLabelBuffer."Label 1" := GllobalELBItemLabelBuffer."Label 1";
                        ELBItemLabelBuffer."Description 1" := GllobalELBItemLabelBuffer."Description 2";
                        ELBItemLabelBuffer."Pack Size" := GllobalELBItemLabelBuffer."Pack Size";
                        ELBItemLabelBuffer.Insert();
                    end;
                end;
            until GllobalELBItemLabelBuffer.Next() = 0;
    end;

    trigger OnPostReport()
    begin
        Printed := true;
        PrintHeader := false;
    end;

    procedure SetGlobals(_Barcode: Text[50]; _NoOfCopies: Integer; _Description: Text[50]; _ItemNo: Code[20]; _UoM: Code[10])
    var
        Item: Record Item;
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        PackSize: Text[50];
        FullDescription: Text[100];
    begin
        if Item.Get(_ItemNo) then begin
            FullDescription := Item.Description;
            if ItemUnitOfMeasure.Get(_ItemNo, 'CS') then
                PackSize := StrSubstNo('Pack: %1', ItemUnitOfMeasure."Qty. per Unit of Measure");
        end;

        if GllobalELBItemLabelBuffer.FindLast() then;

        GllobalELBItemLabelBuffer."Entry No." += 1;
        GllobalELBItemLabelBuffer."Label 1" := _Barcode;
        GllobalELBItemLabelBuffer."No. Of Copies" := _NoOfCopies;
        GllobalELBItemLabelBuffer."Description 1" := _Description; // CopyStr(_Description, 1, 24);
        GllobalELBItemLabelBuffer."Description 2" := DelChr(FullDescription, '<>');
        GllobalELBItemLabelBuffer."Pack Size" := PackSize;
        GllobalELBItemLabelBuffer.Insert();
    end;

    procedure CheckPrinted(): Boolean
    begin
        exit(Printed);
    end;

    procedure SetSourceDocument(_DocumentNo: Code[20]; _DocumentDesc: Text[100])
    begin
        DocumentNo := _DocumentNo;
        DocumentDesc := CopyStr(_DocumentDesc, 1, 24);
        PrintHeader := true;
    end;

    procedure SetLabelFormat(BarcodeSymbology: Enum "Barcode Symbology"; LabelSize: Enum "ELB Label Size")
    begin
        GlobalBarcodeSymbology := BarcodeSymbology;
        GlobalLabelSize := LabelSize;
    end;

    var
        GllobalELBItemLabelBuffer: Record "ELB Item Label Buffer";
        GlobalBarcodeSymbology: Enum "Barcode Symbology";
        GlobalLabelSize: Enum "ELB Label Size";
        Printed: Boolean;
        PrintHeader: Boolean;
        DocumentNo: Code[20];
        DocumentDesc: Text[50];
}