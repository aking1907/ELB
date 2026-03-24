tableextension 50105 "ELB Sales Header" extends "Sales Header" //38
{
    fields
    {
        field(50100; "ELB Delete After Posting"; Boolean)
        {
            Caption = 'ELB Delete After Posting';
            DataClassification = ToBeClassified;
            InitValue = true;
        }
    }

    procedure GetShopifyDocumentNo(): Text[50]
    var
        ELSGeneralSetup: Record "ELB General Setup";
        RecordRef: RecordRef;
        FieldRef: FieldRef;
    begin
        if not ELSGeneralSetup.Get() then exit('');
        if ELSGeneralSetup."Shopify Customer No." = '' then exit('');

        RecordRef.GetTable(Rec);
        if RecordRef.FieldExist(30101) then begin
            FieldRef := RecordRef.Field(30101);
            exit(FieldRef.Value);
        end;
    end;
}
