public with sharing class SEL_Accounts extends dfflib_SObjectSelector {
    public static SEL_Accounts newInstance( dfflib_Database.Context ctx ){
        return ( SEL_Accounts ) dfflib.selector.newInstance( Account.SObjectType, ctx );
    }

    public override Schema.SObjectType getSObjectType(){
        return Account.SObjectType;
    }

    public override List<Schema.SObjectField> getSObjectFieldList(){
        return new List<Schema.SObjectField>{
            Account.Id,
            Account.Name,
            Account.Type
        };
    }

    public List<Account> selectByIds( Set<Id> accountIds ){
        dfflib_QueryFactory qf = newQueryFactory();
        qf.setCondition( 'Id IN :accountIds' );
        return ( List<Account> ) this.executeQuery( qf, new Map<String, Object>{ 'accountIds' => accountIds } );
    }
}
