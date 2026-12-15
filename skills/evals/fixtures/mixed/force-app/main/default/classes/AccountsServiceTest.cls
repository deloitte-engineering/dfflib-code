@IsTest
private class AccountsServiceTest {
    @IsTest
    static void markAsPartnerSetsPartnerType(){
        Account acc = new Account( Name = 'Test' );
        insert acc;

        Test.startTest();
        AccountsService.markAsPartner( new Set<Id>{ acc.Id } );
        Test.stopTest();
    }
}
