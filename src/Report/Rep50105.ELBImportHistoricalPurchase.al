report 50105 "ELB Import Historical Purchase"
{
    Caption = 'ELB Import Historical Purchase';
    ApplicationArea = All;
    DefaultLayout = RDLC;
    UsageCategory = Administration;
    RDLCLayout = './src/Report/RDLC/Rep50105.ELBImportHistoricalPurchase.rdlc';

    dataset
    {
        dataitem(IntegerRecord; "Integer")
        {
            DataItemTableView = sorting(number);
            column(PostingDate; PostingDate) { }
            column(EntryType; EntryType) { }
            column(OrderNo; OrderNo) { }
            column(ItemNo; ItemNo) { }
            column(ProdClassCode; ProdClassCode) { }
            column(ProdLineCode; ProdLineCode) { }
            column(OriginalQuantity; OriginalQuantity) { }
            column(Quantity; Quantity) { }
            column(CostAmount; CostAmount) { }
            column(ItemDescription; ItemDescription) { }
            column(SourceNo; SourceNo) { }
            column(SourceName; SourceName) { }
            column(Cost; Cost) { }
            column(AlternateID; AlternateID) { }
            column(ErrorMessage; ErrorMessage) { }

            trigger OnPreDataItem()
            begin
                IntegerRecord.SetRange(Number, 1);

                if not ExcelTemplate then
                    IntegerRecord.SetRange(Number, 1, TotalRowsCount + 1);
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
        ELBSalesAnalysisLine: Record "ELB Sales Analysis Line";
        TempExcelBuffer: Record "Excel Buffer" temporary;
        FileManagement: Codeunit "File Management";
        TotalRowsCount: Integer;
        PostingDate: Text[250];
        EntryType: Text[250];
        OrderNo: Text[250];
        ItemNo: Text[250];
        ProdClassCode: Text[250];
        ProdLineCode: Text[250];
        OriginalQuantity: Text[250];
        Quantity: Text[250];
        CostAmount: Text[250];
        ItemDescription: Text[250];
        SourceNo: Text[250];
        SourceName: Text[250];
        Cost: Text[250];
        AlternateID: Text[250];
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

    local procedure CheckColumnsName()
    begin
        PostingDate := GetFieldValue(1, 1);
        EntryType := GetFieldValue(1, 2);
        OrderNo := GetFieldValue(1, 3);
        ItemNo := GetFieldValue(1, 4);
        ProdClassCode := GetFieldValue(1, 5);
        ProdLineCode := GetFieldValue(1, 6);
        OriginalQuantity := GetFieldValue(1, 7);
        Quantity := GetFieldValue(1, 8);
        CostAmount := GetFieldValue(1, 9);
        ItemDescription := GetFieldValue(1, 10);
        SourceNo := GetFieldValue(1, 11);
        SourceName := GetFieldValue(1, 12);
        Cost := GetFieldValue(1, 13);
        AlternateID := GetFieldValue(1, 14);

        CheckName('PostingDate', PostingDate);
        CheckName('EntryType', EntryType);
        CheckName('ItemNo', ItemNo);
        CheckName('OrderNo', OrderNo);
        CheckName('ProdClass', ProdClassCode);
        CheckName('ProdLine', ProdLineCode);
        CheckName('OriginalQuantity', OriginalQuantity);
        CheckName('Quantity', Quantity);
        CheckName('CostAmt', CostAmount);
        CheckName('ItemDescription', ItemDescription);
        CheckName('SourceNo', SourceNo);
        CheckName('SourceName', SourceName);
        CheckName('Cost', Cost);
        CheckName('AlternateID', AlternateID);
    end;

    local procedure CheckName(ExpectedName: Text[250]; IncomingName: Text[250])
    begin
        if LowerCase(DelChr(ExpectedName)) <> DelChr(LowerCase(DelChr(IncomingName)), '=', '.') then
            Error('%1 is not expected column name!', IncomingName);
    end;

    local procedure ProcessRecord(RowNo: Integer)
    var
        UpsertRecordHelper: Codeunit "ELB Upsert Record Helper";
        TextVar: Text[2550];
    begin
        if ExcelTemplate then exit;
        if RowNo = 1 then begin
            CheckColumnsName();
            exit;
        end;

        PostingDate := GetFieldValue(RowNo, 1);
        EntryType := GetFieldValue(RowNo, 2);
        OrderNo := GetFieldValue(RowNo, 3);
        ItemNo := GetFieldValue(RowNo, 4);
        ProdClassCode := GetFieldValue(RowNo, 5);
        ProdLineCode := GetFieldValue(RowNo, 6);
        OriginalQuantity := GetFieldValue(RowNo, 7);
        Quantity := GetFieldValue(RowNo, 8);
        CostAmount := GetFieldValue(RowNo, 9);
        ItemDescription := GetFieldValue(RowNo, 10);
        SourceNo := GetFieldValue(RowNo, 11);
        SourceName := GetFieldValue(RowNo, 12);
        Cost := GetFieldValue(RowNo, 13);
        AlternateID := GetFieldValue(RowNo, 14);

        ErrorMessage := '';

        UpsertRecordHelper.OpenContextRecord(Database::"ELB Sales Analysis Line");
        UpsertRecordHelper.SetRunModeValidateField();

        //EntryNo
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Entry No."), '0', false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //EntryType
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Entry Type"), '1', false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //OrderNo
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Order No."), OrderNo, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //ItemNo
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Item No."), ItemNo, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //ItemDescription
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Item Description"), ItemDescription, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //Quantity
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo(Quantity), Quantity, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //OriginalQuantity
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Original Quantity"), OriginalQuantity, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //SourceNo
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Source No."), SourceNo, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //SourceName
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Source Name"), SourceName, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        // Cost
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo(Cost), Cost, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        // CostAmount
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Cost Amount (Actual)"), CostAmount, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        // ProdClassCode
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 2 Code"), ProdClassCode, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        // ProdLineCode
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 3 Code"), ProdLineCode, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //PostingDate
        if (StrLen(PostingDate) > 10) and (StrPos(PostingDate, '0:') > 8) then
            PostingDate := DelChr(CopyStr(PostingDate, 1, StrPos(PostingDate, '0:') - 1));

        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Posting Date"), PostingDate, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //OrderDate
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Order Date"), PostingDate, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //DocumentDate
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Document Date"), PostingDate, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //AlternateID
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Reference No."), AlternateID, false);
        if not UpsertRecordHelper.Run() then begin
            ErrorMessage := GetLastErrorText();
            exit;
        end;

        //Type
        UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo(Type), '1', false);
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