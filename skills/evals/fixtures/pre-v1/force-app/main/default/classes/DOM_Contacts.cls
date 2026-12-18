public with sharing class DOM_Contacts extends fflib_SObjectDomain {
    public static final String LEAD_SOURCE_WEB = 'Web';

    public DOM_Contacts( List<Contact> sObjectList ){
        super( sObjectList, fflib.unitOfWork.newInstance( fflib_Database.Context.FULL ) );
    }

    public static DOM_Contacts newInstance( List<Contact> sObjectList ){
        return ( DOM_Contacts ) fflib.domain.newInstance( sObjectList );
    }

    public void setDefaultLeadSource(){
        List<Contact> contacts = ( List<Contact> ) getRecords();
        for( Integer i = 0; i < contacts.size(); i++ ){
            Contact con = contacts[ i ];
            if( con.LeadSource == null ){
                con.LeadSource = LEAD_SOURCE_WEB;
            }
        }
    }

    public class Constructor implements fflib_SObjectDomain.IConstructable {
        public fflib_SObjectDomain construct( List<SObject> sObjectList ){
            return new DOM_Contacts( ( List<Contact> ) sObjectList );
        }
    }
}
