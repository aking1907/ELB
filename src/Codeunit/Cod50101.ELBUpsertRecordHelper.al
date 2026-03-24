codeunit 50101 "ELB Upsert Record Helper"
{
    trigger OnRun()
    begin
        case RunMode of
            RunMode::"Validate Field":
                ValidateField();

            RunMode::"Insert Record":
                InsertRecord();

            RunMode::"Update Record":
                ModifyRecord();

            RunMode::"Upsert Record":
                UpsertRecord();
        end;
    end;

    procedure SetRunModeValidateField()
    begin
        RunMode := RunMode::"Validate Field";
    end;

    procedure SetRunModeInsertRecord()
    begin
        RunMode := RunMode::"Insert Record";
    end;

    procedure SetRunModeUpdateRecord()
    begin
        RunMode := RunMode::"Update Record";
    end;

    procedure SetRunModeUpsertRecord()
    begin
        RunMode := RunMode::"Upsert Record";
    end;

    procedure OpenContextRecord(RecordNumber: Integer)
    begin
        ContextRecordRef.Open(RecordNumber);
    end;

    procedure CloseContextRecord()
    begin
        ContextRecordRef.Close();
    end;

    procedure SetContextRecord(RecSystemId: Guid)
    begin
        ContextRecordRef.GetBySystemId(RecSystemId);
    end;

    procedure SetContextFieldValue(FieldNo: Integer; FieldValue: Text; CheckIsEmpty: Boolean)
    begin
        ContextFieldNo := FieldNo;
        ContextFieldValue := FieldValue;
        ContextCheckIsEmpty := CheckIsEmpty;
    end;

    procedure GetContextRecord(var Variant: Variant)
    begin
        Variant := ContextRecordRef;
    end;

    local procedure ValidateField()
    begin
        ValidateField(ContextRecordRef, ContextFieldNo, ContextFieldValue, ContextCheckIsEmpty);
    end;

    local procedure ValidateField(RecordRef: RecordRef; FieldNo: Integer; FieldValue: Text; CheckIsEmpty: Boolean)
    var
        TypeHelper: Codeunit "Type Helper";
        FieldRef: FieldRef;
        DateFormulaVar: DateFormula;
        BooleanVar: Boolean;
        DateVar: Date;
        DatetimeVar: DateTime;
        TimeVar: Time;
        DurationVar: Duration;
        IntegerVar: Integer;
        BigIntegerVar: BigInteger;
        DecimalVar: Decimal;
        Variant: Variant;
    begin
        FieldRef := RecordRef.Field((FieldNo));

        if CheckIsEmpty and (FieldValue = '') then
            FieldRef.FieldError();

        case FieldRef.Type of
            FieldRef.Type::Code, FieldRef.Type::Text:
                begin
                    FieldRef.Validate(FieldValue);
                    exit;
                end;

            FieldRef.Type::Boolean:
                Variant := BooleanVar;

            FieldRef.Type::Date:
                Variant := DateVar;

            FieldRef.Type::DateTime:
                Variant := DatetimeVar;

            FieldRef.Type::DateFormula:
                Variant := DateFormulaVar;

            FieldRef.Type::Time:
                Variant := TimeVar;

            FieldRef.Type::Duration:
                Variant := DurationVar;

            FieldRef.Type::Integer, FieldRef.Type::Option:
                Variant := IntegerVar;

            FieldRef.Type::BigInteger:
                Variant := BigIntegerVar;

            FieldRef.Type::Decimal:
                Variant := DecimalVar;
            else
                Error(FieldTypeErr, FieldRef.Caption, FieldRef.Type);
        end;

        TypeHelper.Evaluate(Variant, FieldValue, '', 'en-US');
        FieldRef.Validate(Variant);
    end;

    local procedure InsertRecord()
    begin
        ContextRecordRef.Insert(true);
    end;

    local procedure ModifyRecord()
    begin
        ContextRecordRef.Modify(true);
    end;

    local procedure UpsertRecord()
    begin
        if not ContextRecordRef.Insert(true) then
            ContextRecordRef.Modify(true);
    end;

    var
        ContextRecordRef: RecordRef;
        ContextFieldNo: Integer;
        ContextFieldValue: Text;
        ContextCheckIsEmpty: Boolean;
        FieldTypeErr: Label 'Error during validation Field %1. Field type %2 is not supported.', Comment = '%1 Field Caption, %2 Field Type';
        RunMode: Option " ","Validate Field","Insert Record","Update Record","Upsert Record";
}
