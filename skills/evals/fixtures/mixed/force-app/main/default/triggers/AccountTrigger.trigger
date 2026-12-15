trigger AccountTrigger on Account ( before insert, after update ){
    fflib_SObjectDomain.triggerHandler( Accounts.class );
}
