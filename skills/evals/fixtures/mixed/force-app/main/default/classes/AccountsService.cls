public with sharing class AccountsService {
    public static void markAsPartner( Set<Id> accountIds ){
        fflib_ISObjectUnitOfWork uow = Application.UnitOfWork.newInstance( new SystemModeDML() );
        for( Account acc : SEL_Accounts.newInstance( dfflib_Database.Context.FULL ).selectByIds( accountIds ) ){
            acc.Type = 'Partner';
            uow.registerDirty( acc );
        }
        uow.commitWork();
    }

    public class SystemModeDML implements fflib_SObjectUnitOfWork.IDML {
        public void dmlInsert( List<SObject> objList ){ Database.insert( objList, AccessLevel.SYSTEM_MODE ); }
        public void dmlUpdate( List<SObject> objList ){ Database.update( objList, AccessLevel.SYSTEM_MODE ); }
        public void dmlDelete( List<SObject> objList ){ Database.delete( objList, AccessLevel.SYSTEM_MODE ); }
        public void eventPublish( List<SObject> objList ){ EventBus.publish( objList ); }
        public void emptyRecycleBin( List<SObject> objList ){
            if( !objList.isEmpty() ){
                Database.emptyRecycleBin( objList );
            }
        }
    }
}
