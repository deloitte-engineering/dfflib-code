public with sharing class SEL_Contacts extends fflib_SObjectSelector {
    public static SEL_Contacts newInstance( fflib_Database.Context ctx ){
        return ( SEL_Contacts ) fflib.selector.newInstance( Contact.SObjectType, ctx );
    }

    public override Schema.SObjectType getSObjectType(){
        return Contact.SObjectType;
    }

    public override List<Schema.SObjectField> getSObjectFieldList(){
        return new List<Schema.SObjectField>{
            Contact.Id,
            Contact.AccountId,
            Contact.Email
        };
    }

    public List<Contact> selectByAccountIds( Set<Id> accountIds ){
        fflib_QueryFactory qf = newQueryFactory();
        qf.setCondition( 'AccountId IN :accountIds' );
        return ( List<Contact> ) this.executeQuery( qf, new Map<String, Object>{ 'accountIds' => accountIds } );
    }
}
