public with sharing class Accounts extends fflib_SObjectDomain {
    public Accounts( List<Account> records ){
        super( records );
    }

    public override void onBeforeInsert(){
        for( Account acc : ( List<Account> ) Records ){
            if( acc.Type == null ){
                acc.Type = 'Customer';
            }
        }
    }

    public override void onAfterUpdate( Map<Id, SObject> existingRecords ){
        for( Account acc : ( List<Account> ) Records ){
            List<Contact> contacts = [SELECT Id, Email FROM Contact WHERE AccountId = :acc.Id];
            for( Contact con : contacts ){
                con.Email = null;
            }
            update contacts;
        }
    }

    public class Constructor implements fflib_SObjectDomain.IConstructable {
        public fflib_SObjectDomain construct( List<SObject> records ){
            return new Accounts( records );
        }
    }
}
