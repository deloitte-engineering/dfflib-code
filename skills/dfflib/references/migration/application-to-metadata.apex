/*
Source: https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#migrate-metadata-creation-script
dfflib-version: 1.0.0
Licence: BSD-3-Clause (dfflib-code)

HUMAN-ONLY: the developer runs this as Anonymous Apex in a sandbox. Keep dryRun = true first and
read the debug log. Set dryRun = false to enqueue the deployment of the metadata records.
Running this as Anonymous Apex is unverified: dry run first in a sandbox.
The script sets Is_Trigger_Disabled__c (no effect in v1.0.0; see concepts/metadata-config.md).

Placeholders (replace all before running):
| placeholder             | meaning                                         | classic fflib default |
| ----------------------- | ----------------------------------------------- | --------------------- |
| {{APPLICATION_CLASS}}   | Apex class holding the factory fields           | Application           |
| {{UOW_FIELD}}           | static field: UnitOfWorkFactory                 | UnitOfWork            |
| {{SELECTOR_FIELD}}      | static field: SelectorFactory                   | Selector              |
| {{DOMAIN_FIELD}}        | static field: DomainFactory                     | Domain                |
| {{SERVICE_FIELD}}       | static field: ServiceFactory                    | Service               |
The developer confirms the actual names in their Application class.
Set a source variable to null to skip that layer.
*/

// ================================ CONFIGURE ================================
Boolean dryRun = true;          // true: only debug the records, false: enqueue the deployment
String objectPrefix = '';       // optional prefix of the custom metadata object API names
Integer uowSortOrderStep = 10;  // SortOrder__c increment for the Unit of Work records

// Point to the factories of your application class, set one to null to skip it
fflib_Application.UnitOfWorkFactory sourceUnitOfWork = {{APPLICATION_CLASS}}.{{UOW_FIELD}};
fflib_Application.SelectorFactory sourceSelector = {{APPLICATION_CLASS}}.{{SELECTOR_FIELD}};
fflib_Application.DomainFactory sourceDomain = {{APPLICATION_CLASS}}.{{DOMAIN_FIELD}};
fflib_Application.ServiceFactory sourceService = {{APPLICATION_CLASS}}.{{SERVICE_FIELD}};
// ===========================================================================

// Readers: a subclass may access the protected maps of the factories, so fflib_Application stays untouched
public class UnitOfWorkReader extends fflib_Application.UnitOfWorkFactory{
    public List<SObjectType> read( fflib_Application.UnitOfWorkFactory source ){ return source.m_objectTypes; }
}
public class SelectorReader extends fflib_Application.SelectorFactory{
    public Map<SObjectType, Type> read( fflib_Application.SelectorFactory source ){ return source.m_sObjectBySelectorType; }
}
public class DomainReader extends fflib_Application.DomainFactory{
    public Map<Object, Type> read( fflib_Application.DomainFactory source ){ return source.constructorTypeByObject; }
}
public class ServiceReader extends fflib_Application.ServiceFactory{
    public Map<Type, Type> read( fflib_Application.ServiceFactory source ){ return source.m_serviceInterfaceTypeByServiceImplType; }
}

// Builds valid custom metadata records and collects them in one deploy container
public class RecordBuilder{
    public Metadata.DeployContainer container = new Metadata.DeployContainer();
    public Integer recordCount = 0;
    private String objectPrefix;
    private Set<String> usedFullNames = new Set<String>();

    public RecordBuilder( String objectPrefix ){
        this.objectPrefix = objectPrefix == null ? '' : objectPrefix;
    }

    public void add( String typeName, String recordName, String label, Map<String, Object> valueByField ){
        String baseName = toDeveloperName( recordName );
        String developerName = baseName;
        Integer suffix = 2;
        while( usedFullNames.contains( typeName + '.' + developerName ) ){
            String suffixText = '_' + suffix++;
            developerName = baseName.left( 40 - suffixText.length() ).removeEnd( '_' ) + suffixText;
        }
        usedFullNames.add( typeName + '.' + developerName );

        Metadata.CustomMetadata record = new Metadata.CustomMetadata();
        record.fullName = objectPrefix + typeName + '.' + developerName;
        record.label = label.left( 40 );
        for( String field : valueByField.keySet() ){
            Metadata.CustomMetadataValue fieldValue = new Metadata.CustomMetadataValue();
            fieldValue.field = field;
            fieldValue.value = valueByField.get( field );
            record.values.add( fieldValue );
        }
        container.addMetadata( record );
        recordCount++;
        System.debug( '*** ' + record.fullName + ' [' + record.label + '] ' + valueByField );
    }

    // DeveloperName: max 40 chars, alphanumeric and underscores, starts with a letter, no double or trailing underscores
    private String toDeveloperName( String value ){
        String name = value.replaceAll( '[^A-Za-z0-9]+', '_' ).replaceAll( '^_+|_+$', '' );
        if( String.isBlank( name ) || !name.left( 1 ).isAlpha() ){
            name = 'X_' + name;
        }
        return name.left( 40 ).removeEnd( '_' );
    }
}

RecordBuilder builder = new RecordBuilder( objectPrefix );

// Domain entries
if( sourceDomain != null ){
    Map<Object, Type> domainMapping = new DomainReader().read( sourceDomain );
    for( Object key : domainMapping.keySet() ){
        if( !( key instanceof SObjectType ) ){
            System.debug( '*** Skipped domain ' + key + ': only SObjectType keys are supported by Dfflib_Domain_Config__mdt' );
            continue;
        }
        SObjectType objType = ( SObjectType ) key;
        String objTypeString = String.valueOf( objType );
        builder.add( 'Dfflib_Domain_Config', objTypeString, objType.getDescribe().getLabel(), new Map<String, Object>{
            'SObjectType__c' => objTypeString,
            'Implementation_Type__c' => domainMapping.get( key ).getName(),
            'Is_Trigger_Disabled__c' => false
        } );
    }
}

// Selector entries
if( sourceSelector != null ){
    Map<SObjectType, Type> selectorMapping = new SelectorReader().read( sourceSelector );
    for( SObjectType objType : selectorMapping.keySet() ){
        String objTypeString = String.valueOf( objType );
        builder.add( 'Dfflib_Selector_Config', objTypeString, objType.getDescribe().getLabel(), new Map<String, Object>{
            'SObjectType__c' => objTypeString,
            'Implementation_Type__c' => selectorMapping.get( objType ).getName()
        } );
    }
}

// Service entries, named after the interface as that is the lookup key
if( sourceService != null ){
    Map<Type, Type> serviceMapping = new ServiceReader().read( sourceService );
    for( Type interfaceType : serviceMapping.keySet() ){
        String interfaceName = interfaceType.getName();
        builder.add( 'Dfflib_Service_Config', interfaceName, interfaceName, new Map<String, Object>{
            'Interface_Type__c' => interfaceName,
            'Implementation_Type__c' => serviceMapping.get( interfaceType ).getName()
        } );
    }
}

// Unit of Work entries, keeping the order of the legacy list
if( sourceUnitOfWork != null ){
    List<SObjectType> uowTypes = new UnitOfWorkReader().read( sourceUnitOfWork );
    for( Integer i = 0; uowTypes != null && i < uowTypes.size(); i++ ){
        String objTypeString = String.valueOf( uowTypes[ i ] );
        builder.add( 'Dfflib_UOW_Config', objTypeString, uowTypes[ i ].getDescribe().getLabel(), new Map<String, Object>{
            'SObjectType__c' => objTypeString,
            'SortOrder__c' => Decimal.valueOf( ( i + 1 ) * uowSortOrderStep )
        } );
    }
}

if( builder.recordCount == 0 ){
    System.debug( '*** Nothing to deploy' );
} else if( dryRun ){
    System.debug( '*** Dry run: ' + builder.recordCount + ' records prepared, nothing deployed. Set dryRun = false to deploy.' );
} else{
    // No callback: an Anonymous Apex callback class makes the deployment fail with UNKNOWN_EXCEPTION
    Id jobId = Metadata.Operations.enqueueDeployment( builder.container, null );
    System.debug( '*** Deployment of ' + builder.recordCount + ' records enqueued, job Id: ' + jobId );
}
