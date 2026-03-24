report 50100 "ELB Import Barcode Item Ref."
{
    ApplicationArea = All;
    Caption = 'ELB Import Barcode Item References';
    DefaultLayout = RDLC;
    UsageCategory = Administration;
    RDLCLayout = './src/Report/RDLC/Rep50100.ELBImportBarcodeItemRef.rdlc';

    dataset
    {
        dataitem(IntegerRecord; "Integer")
        {
            DataItemTableView = sorting(number);
            column(ItemNo; ItemNo) { }
            // column(VariantCode; VariantCode) { }
            column(UnitOfMeasure; UnitOfMeasure) { }
            column(ReferenceType; ReferenceType) { }
            column(ReferenceTypeNo; ReferenceTypeNo) { }
            column(ReferenceNo; ReferenceNo) { }
            column(Print; Print) { }
            column(StartingDate; StartingDate) { }
            column(EndingDate; EndingDate) { }
            column(ErrorMessage; ErrorMessage) { }

            trigger OnPreDataItem()
            begin
                IntegerRecord.SetRange(Number, 1);

                if not ExcelTemplate then
                    IntegerRecord.SetRange(Number, 2, TotalRowsCount + 1);
            end;

            trigger OnAfterGetRecord()
            begin
                if not ExcelTemplate then
                    ProcessRecord(Number);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                field(ServerFileName; ExcelServerFileName)
                {
                    ApplicationArea = All;
                    Caption = 'File Name';
                    ToolTip = 'Specifies the File Name field.';

                    trigger OnAssistEdit()
                    begin
                        if not UploadIntoStream(UploadExcelMsg, '', 'Excel Files (*.xlsx)|*.xlsx', FromServerFileName, InStream) then
                            exit;

                        if FromServerFileName <> '' then
                            ExcelServerFileName := FileManagement.GetFileName(FromServerFileName)
                        else
                            Error(FileDoesNotExistErr);
                    end;

                }
                field(SheetName; ExcelSheetName)
                {
                    ApplicationArea = All;
                    Caption = 'Sheet Name';
                    ToolTip = 'Specifies the Sheet Name field.';

                    trigger OnAssistEdit()
                    begin
                        ExcelSheetName := TempExcelBuffer.SelectSheetsNameStream(InStream);
                        if ExcelSheetName = '' then
                            Error('');
                    end;

                }
                field(Template; ExcelTemplate)
                {
                    ApplicationArea = All;
                    Caption = 'Template';
                    ToolTip = 'Specifies the Template field.';
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }

    var
        ELBBarcodeItemReference: Record "ELB Barcode Item Reference";
        TempExcelBuffer: Record "Excel Buffer" temporary;
        FileManagement: Codeunit "File Management";
        TotalRowsCount: Integer;
        ItemNo: Text[250];
        VariantCode: Text[250];
        ReferenceType: Text[250];
        UnitOfMeasure: Text[250];
        ReferenceNo: Text[250];
        Print: Text[250];
        StartingDate: Text[250];
        EndingDate: Text[250];
        ReferenceTypeNo: Text[250];
        ErrorMessage: Text;
        ExcelSheetName: Text;
        ExcelServerFileName: Text;
        FromServerFileName: Text;
        ExcelTemplate: Boolean;
        InStream: InStream;
        UploadExcelMsg: Label 'Import File';
        FileDoesNotExistErr: Label 'File does not exist!';

    trigger OnPreReport()
    begin
        if ExcelTemplate then exit;

        ErrorMessage := TempExcelBuffer.OpenBookStream(InStream, ExcelSheetName);
        if ErrorMessage <> '' then
            Error(ErrorMessage);

        TempExcelBuffer.ReadSheet();

        TempExcelBuffer.FindFirst();
        TempExcelBuffer.SetFilter("Row No.", '<>1');
        TempExcelBuffer.SetRange("Column No.", TempExcelBuffer."Column No.");
        TotalRowsCount := TempExcelBuffer.Count;
        TempExcelBuffer.Reset();
    end;

    local procedure GetFieldValue(RowNo: Integer; ColumnNo: Integer): Text[250]
    begin
        if TempExcelBuffer.Get(RowNo, ColumnNo) then
            exit(DelChr(TempExcelBuffer."Cell Value as Text", '=', ','));

        exit('');
    end;

    local procedure ProcessRecord(RowNo: Integer)
    var
        UpsertRecordHelper: Codeunit "ELB Upsert Record Helper";
        TextVar: Text[2550];
    begin
        if ExcelTemplate then exit;

        ItemNo := GetFieldValue(RowNo, 1);
        // VariantCode := GetFieldValue(RowNo, 2);
        UnitOfMeasure := GetFieldValue(RowNo, 2);
        ReferenceType := GetFieldValue(RowNo, 3);
        ReferenceTypeNo := GetFieldValue(RowNo, 4);
        ReferenceNo := GetFieldValue(RowNo, 5);
        Print := LowerCase(GetFieldValue(RowNo, 6));
        StartingDate := GetFieldValue(RowNo, 7);
        EndingDate := GetFieldValue(RowNo, 8);
        ErrorMessage := '';

        UpsertRecordHelper.OpenContextRecord(Database::"ELB Barcode Item Reference");
        UpsertRecordHelper.SetRunModeValidateField();

        //ItemNo
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Item No."), ItemNo, true);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //VariantCode
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Variant Code"), VariantCode, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //UnitOfMeasure
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Unit of Measure Code"), UnitOfMeasure, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //RefferenceType
        TextVar := '';
        if ReferenceType = '' then
            TextVar := Format(ELBBarcodeItemReference."Reference Type"::Manufacturer.AsInteger())
        else
            if LowerCase(ReferenceType) = LowerCase(Format(ELBBarcodeItemReference."Reference Type"::Customer)) then
                TextVar := Format(ELBBarcodeItemReference."Reference Type"::"Customer".AsInteger())
            else
                if LowerCase(ReferenceType) = LowerCase(Format(ELBBarcodeItemReference."Reference Type"::CustomerPriceGroup)) then
                    TextVar := Format(ELBBarcodeItemReference."Reference Type"::CustomerPriceGroup.AsInteger())
                else begin
                    ErrorMessage := StrSubstNo('Reference Type %1 has not been found.', ReferenceType);
                    exit;
                end;

        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Reference Type"), TextVar, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //ReferenceTypeNo
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Reference Type No."), ReferenceTypeNo, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //ReferenceNo
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Reference No."), ReferenceNo, true);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //Print
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo(Print), Print, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //StartingDate
        if (Print = '') or (Print = '0') or (Print = 'no') then Print := 'false';
        if (Print = '1') or (Print = 'yes') then Print := 'true';
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Starting Date"), StartingDate, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //EndingDate
        UpsertRecordHelper.SetContextFieldValue(ELBBarcodeItemReference.FieldNo("Ending Date"), EndingDate, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //Insert record
        UpsertRecordHelper.SetRunModeInsertRecord();
        if UpsertRecordHelper.Run() then
            Commit()
        else
            ErrorMessage := GetLastErrorText();

    end;
}