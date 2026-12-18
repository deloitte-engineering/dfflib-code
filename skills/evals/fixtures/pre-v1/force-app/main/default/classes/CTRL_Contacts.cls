public with sharing class CTRL_Contacts {
    @AuraEnabled
    public static void clearContactEmailsForAccounts( List<Id> accountIds ){
        fflib_ISObjectUnitOfWork uow = fflib.unitOfWork.newInstance( fflib_Database.Context.FULL );
        List<Contact> contacts = SEL_Contacts.newInstance( fflib_Database.Context.FULL )
            .selectByAccountIds( new Set<Id>( accountIds ) );
        for( Integer i = 0; i < contacts.size(); i++ ){
            contacts[ i ].Email = null;
            uow.registerDirty( contacts[ i ] );
        }
        uow.commitWork();
    }
}
