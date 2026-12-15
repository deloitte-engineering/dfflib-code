public with sharing class ContactsSelector extends fflib_SObjectSelector {
    public static ContactsSelector newInstance(){
        return ( ContactsSelector ) Application.Selector.newInstance( Contact.SObjectType );
    }

    public Schema.SObjectType getSObjectType(){
        return Contact.SObjectType;
    }

    public List<Schema.SObjectField> getSObjectFieldList(){
        return new List<Schema.SObjectField>{
            Contact.Id,
            Contact.AccountId,
            Contact.Email
        };
    }

    public List<Contact> selectByAccountIds( Set<Id> accountIds ){
        return ( List<Contact> ) Database.query(
            newQueryFactory().setCondition( 'AccountId IN :accountIds' ).toSOQL()
        );
    }
}
