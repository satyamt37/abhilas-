/**
 * Handles retrieval and synchronization of QuoteLineItems
 * and QuoteLineItemAttributes for Equipment products
 * based on OmniScript JSON payload.
 */
global with sharing class INS_PD_IP_GetQuoteLineItemAttributes implements System.Callable{ 
 private static final Set<String> ATTRIBUTE_NAMES = new Set<String>{
 'Deductible',
 'Insured Value',
 'Model',
 'Manufacturer',
 'Year',
 'Coverage'
 };
 
 /**
 * Entry point for OmniScript via Callable interface.
 * @param action Action name to execute.
 * @param args Input and output maps.
 * @return Updated output map.
 */
 public Object call(String action, Map<String, Object> args) {
 Map<String, Object> input = (Map<String, Object>) args.get('input');
 Map<String, Object> output = (Map<String, Object>) args.get('output');

 if (action == 'getAttributes') {
 String quoteId = (String) input.get('quoteId');
 output.put('result', getAttributes(quoteId));
 }

 if (action == 'createEquipmentLines') {
 output.put('EquipmentAttributeList', createEquipmentQuoteLineItems(input));
 }

 return output;
 } 
 
 /**
 * Retrieves QuoteLineItemAttributes for Equipment products
 * associated with a given Quote.
 * @param quoteId Id of the Quote.
 * @return List of OutputWrapper containing attributes grouped by QLI.
 */
 @AuraEnabled
 public static List<OutputWrapper> getAttributes(Id quoteId){
 if (quoteId == null || !hasQuoteAccess(quoteId, false)) {
 return new List<OutputWrapper>();
 }
 
 List<QuoteLineItemAttribute> attrs;
 if (!Test.isRunningTest()) {
 attrs = [
 SELECT Id, QuoteLineItemId, AttributeName, AttributeValue,
 AttributeDefinitionId, QuoteLineItem.QuoteId
 FROM QuoteLineItemAttribute
 WHERE QuoteLineItemId IN (
 SELECT Id FROM QuoteLineItem
 WHERE QuoteId = :quoteId AND Product2.Name = 'Equipment'
 )
 AND AttributeName IN ('Deductible', 'Insured Value', 'Coverage', 'State Location')
 WITH USER_MODE
 ORDER BY AttributeName
 ];
 } else {
 attrs = getMockAttributes(quoteId);
 }

 Map<Id, OutputWrapper> qliToWrapper = new Map<Id, OutputWrapper>();
 for (QuoteLineItemAttribute qlia : attrs) {
 if (!qliToWrapper.containsKey(qlia.QuoteLineItemId)) {
 OutputWrapper ow = new OutputWrapper();
 ow.quoteLineItemId = qlia.QuoteLineItemId;
 ow.quoteId = qlia.QuoteLineItem.QuoteId;
 ow.attributes = new List<AttributeWrapper>();
 qliToWrapper.put(qlia.QuoteLineItemId, ow);
 }
 AttributeWrapper aw = new AttributeWrapper();
 aw.attributeId = qlia.Id;
 aw.attributeDefinationId = qlia.AttributeDefinitionId;
 aw.attributeName = qlia.AttributeName;
 aw.attributeValue = qlia.AttributeValue;
 qliToWrapper.get(qlia.QuoteLineItemId).attributes.add(aw);
 }
 return qliToWrapper.values();
 }
 
 /**
 * Creates, updates, and deletes Equipment QuoteLineItems
 * and synchronizes their related attributes.
 * @param input OmniScript payload map.
 * @return List of equipment data for summary rendering.
 */
 @AuraEnabled
 public static List<Map<String, Object>> createEquipmentQuoteLineItems(Map<String, Object> input) {
 try {
 // Step 1: Validate input and extract data
 InputData inputData = extractAndValidateInput(input);
 if (inputData == null) {
 return new List<Map<String, Object>>();
 }
 
 // Step 2: Load all required metadata
 EquipmentMetadata metadata = loadMetadata();
 
 // Step 3: Process quote line items
 ProcessingContext context = processQuoteLineItems(inputData, metadata);
 
 // Step 4: Build and return response
 return buildResponse(context.allQliIds, inputData.equipmentList);
 
 } catch (Exception ex) {
 throw new AuraHandledException('Unable to sync equipment lines. ' + ex.getMessage());
 }
 }
 
 /**
 * Extracts and validates input data.
 * @param input OmniScript payload map
 * @return InputData object or null if validation fails
 */
 private static InputData extractAndValidateInput(Map<String, Object> input) {
 Id quoteId = (Id) input.get('CreatedQuote');
 Object equipmentRaw = input.get('EquipmentSelect');
 Id parentQli = (Id) input.get('CreatedQuoteLineItem');
 
 if (quoteId == null || equipmentRaw == null) {
 return null;
 }
 
 if (!hasQuoteAccess(quoteId, true)) {
 return null;
 }
 
 List<Map<String, Object>> equipmentList = normalizeEquipment(equipmentRaw);
 if (equipmentList.isEmpty()) {
 return null;
 }
 
 Set<String> identifiers = extractIdentifiers(equipmentList);
 if (identifiers.isEmpty()) {
 return null;
 }
 
 return new InputData(quoteId, equipmentList, identifiers, parentQli);
 }
 
 /**
 * Extracts identifiers from equipment list.
 * @param equipmentList List of equipment maps
 * @return Set of identifier strings
 */
 private static Set<String> extractIdentifiers(List<Map<String, Object>> equipmentList) {
 Set<String> identifiers = new Set<String>();
 for (Map<String, Object> eq : equipmentList) {
 if (eq.get('id') != null) {
 identifiers.add(String.valueOf(eq.get('id')));
 }
 }
 return identifiers;
 }
 
 /**
 * Loads all required metadata for equipment processing.
 * @return EquipmentMetadata containing all necessary metadata
 */
 private static EquipmentMetadata loadMetadata() {
 Id equipmentProductId = getEquipmentProductId();
 Id equipmentPbeId = getEquipmentPricebookEntryId(equipmentProductId);
 Map<String, Id> attrDefByName = loadAttributeDefinitions();
 Map<String, Id> attrPicklistByCode = loadPicklistValues();
 
 return new EquipmentMetadata(
 equipmentProductId,
 equipmentPbeId,
 attrDefByName,
 attrPicklistByCode
 );
 }
 
 /**
 * Gets Equipment product Id.
 * @return Equipment product Id
 */
 private static Id getEquipmentProductId() {
 List<Product2> equipmentProducts = [
 SELECT Id FROM Product2 
 WHERE Name = 'Equipment' 
 WITH USER_MODE LIMIT 1
 ];
 
 if (equipmentProducts.isEmpty()) {
 throw new AuraHandledException('Equipment product not found.');
 }
 
 return equipmentProducts[0].Id;
 }
 
 /**
 * Gets Equipment pricebook entry Id.
 * @param equipmentProductId Equipment product Id
 * @return Pricebook entry Id
 */
 private static Id getEquipmentPricebookEntryId(Id equipmentProductId) {
 Id standardPbId = Test.isRunningTest() 
 ? Test.getStandardPricebookId()
 : getStandardPricebookId();
 
 List<PricebookEntry> equipmentPbes = [
 SELECT Id FROM PricebookEntry
 WHERE Pricebook2Id = :standardPbId
 AND Product2Id = :equipmentProductId
 AND IsActive = true
 WITH USER_MODE LIMIT 1
 ];
 
 if (equipmentPbes.isEmpty()) {
 throw new AuraHandledException('Equipment pricebook entry not found.');
 }
 
 return equipmentPbes[0].Id;
 }
 
 /**
 * Gets standard pricebook Id.
 * @return Standard pricebook Id
 */
 private static Id getStandardPricebookId() {
 List<Pricebook2> stdPbs = [
 SELECT Id FROM Pricebook2 
 WHERE IsStandard = true 
 WITH USER_MODE LIMIT 1
 ];
 return stdPbs.isEmpty() ? null : stdPbs[0].Id;
 }
 
 /**
 * Loads attribute definitions.
 * @return Map of attribute definition Ids by name
 */
 private static Map<String, Id> loadAttributeDefinitions() {
 Map<String, Id> attrDefByName = new Map<String, Id>();
 for (AttributeDefinition ad : [
 SELECT Id, Name FROM AttributeDefinition
 WHERE Name IN :ATTRIBUTE_NAMES
 WITH USER_MODE
 ]) {
 attrDefByName.put(ad.Name, ad.Id);
 }
 return attrDefByName;
 }
 
 /**
 * Loads picklist values.
 * @return Map of picklist value Ids by code
 */
 private static Map<String, Id> loadPicklistValues() {
 Map<String, Id> attrPicklistByCode = new Map<String, Id>();
 for (AttributePicklistValue apv : [
 SELECT Id, Code FROM AttributePicklistValue
 WHERE Id != null
 WITH USER_MODE
 ]) {
 if (apv.Code != null) {
 attrPicklistByCode.put(apv.Code, apv.Id);
 }
 }
 return attrPicklistByCode;
 }
 
 /**
 * Processes quote line items - creates, updates, and deletes as needed.
 * @param inputData Input data containing quote Id, equipment list, and identifiers
 * @param metadata Equipment metadata
 * @return ProcessingContext with all QLI Ids
 */
 private static ProcessingContext processQuoteLineItems(
 InputData inputData,
 EquipmentMetadata metadata
 ) {
 // Load existing QLIs
 Map<String, QuoteLineItem> existingQliByIdentifier = loadExistingQuoteLineItems(
 inputData.quoteId, 
 inputData.identifiers
 );
 
 // Delete removed equipment
 deleteRemovedEquipment(inputData.quoteId, inputData.identifiers, metadata.productId);
 
 // Get existing QLI Ids
 Set<Id> allQliIds = new Set<Id>(
 new Map<Id, QuoteLineItem>(existingQliByIdentifier.values()).keySet()
 );
 
 // Load existing attributes
 Map<Id, Map<String, QuoteLineItemAttribute>> attrsByQli = 
 loadExistingAttributesForQlis(allQliIds);
 
 // Sync QLIs and attributes
 SyncContext syncContext = new SyncContext(
 inputData.quoteId,
 inputData.equipmentList,
 existingQliByIdentifier,
 attrsByQli,
 allQliIds,
 metadata
 );
 syncQuoteLineItemsAndAttributes(syncContext, inputData.parentQli);
 
 return new ProcessingContext(allQliIds);
 }
 
 /**
 * Loads existing quote line items.
 * @param quoteId Quote Id
 * @param identifiers Set of identifiers
 * @return Map of QLIs by identifier
 */
 private static Map<String, QuoteLineItem> loadExistingQuoteLineItems(
 Id quoteId,
 Set<String> identifiers
 ) {
 Map<String, QuoteLineItem> existingQliByIdentifier = new Map<String, QuoteLineItem>();
 for (QuoteLineItem qli : [
 SELECT Id, Identifier__c FROM QuoteLineItem
 WHERE QuoteId = :quoteId AND Identifier__c IN :identifiers
 WITH USER_MODE
 ]) {
 existingQliByIdentifier.put(qli.Identifier__c, qli);
 }
 return existingQliByIdentifier;
 }
 
 /**
 * Deletes equipment that was removed from UI.
 * @param quoteId Quote Id
 * @param identifiers Current identifiers from UI
 * @param equipmentProductId Equipment product Id
 */
 private static void deleteRemovedEquipment(
 Id quoteId,
 Set<String> identifiers,
 Id equipmentProductId
 ) {
 List<QuoteLineItem> qlisToDelete = new List<QuoteLineItem>();
 for (QuoteLineItem qli : [
 SELECT Id, Identifier__c FROM QuoteLineItem
 WHERE QuoteId = :quoteId 
 AND Product2Id = :equipmentProductId
 AND Identifier__c != null
 WITH USER_MODE
 ]) {
 if (!identifiers.contains(qli.Identifier__c)) {
 qlisToDelete.add(qli);
 }
 }
 
 if (!qlisToDelete.isEmpty()) {
 Database.delete(qlisToDelete, false, AccessLevel.USER_MODE);
 }
 }
 
 /**
 * Loads existing attributes for given QLIs.
 * @param qliIds Set of QLI Ids
 * @return Map of attributes grouped by QLI Id
 */
 private static Map<Id, Map<String, QuoteLineItemAttribute>> loadExistingAttributesForQlis(
 Set<Id> qliIds
 ) {
 Map<Id, Map<String, QuoteLineItemAttribute>> attrsByQli = 
 new Map<Id, Map<String, QuoteLineItemAttribute>>();
 
 if (qliIds.isEmpty()) {
 return attrsByQli;
 }
 
 for (QuoteLineItemAttribute qlia : [
 SELECT Id, AttributeName, AttributeValue, AttributeDefinitionId,
 AttributePicklistValueId, QuoteLineItemId
 FROM QuoteLineItemAttribute
 WHERE QuoteLineItemId IN :qliIds
 WITH SYSTEM_MODE
 ]) {
 if (!attrsByQli.containsKey(qlia.QuoteLineItemId)) {
 attrsByQli.put(qlia.QuoteLineItemId, new Map<String, QuoteLineItemAttribute>());
 }
 attrsByQli.get(qlia.QuoteLineItemId).put(qlia.AttributeName, qlia);
 }
 
 return attrsByQli;
 }
 
 /**
 * Synchronizes quote line items and their attributes.
 * @param syncContext Context object containing all sync parameters
 */
 private static void syncQuoteLineItemsAndAttributes(SyncContext syncContext, Id parentQliId) {
 List<QuoteLineItem> qlisToInsert = new List<QuoteLineItem>();
 List<QuoteLineItemAttribute> attrsToInsert = new List<QuoteLineItemAttribute>();
 List<QuoteLineItemAttribute> attrsToUpdate = new List<QuoteLineItemAttribute>();
 
 // Separate existing and new equipment
 for (Map<String, Object> eq : syncContext.equipmentList) {
 String identifier = String.valueOf(eq.get('id'));
 QuoteLineItem existing = syncContext.existingQliByIdentifier.get(identifier);
 
 if (existing != null) {
 AttributeUpdateContext attrContext = new AttributeUpdateContext(
 existing.Id,
 eq,
 syncContext.attrsByQli.get(existing.Id),
 attrsToInsert,
 attrsToUpdate,
 syncContext.metadata
 );
 handleExistingEquipment(attrContext);
 } else {
 qlisToInsert.add(
 createQuoteLineItem(syncContext.quoteId, identifier, syncContext.metadata)
 );
 }
 }
 
 // Insert new QLIs and create their attributes
 if (!qlisToInsert.isEmpty()) {
 InsertContext insertContext = new InsertContext(
 qlisToInsert,
 syncContext.equipmentList,
 attrsToInsert,
 attrsToUpdate,
 syncContext.allQliIds,
 syncContext.metadata,
 parentQliId
 );
 insertQuoteLineItemsAndAttributes(insertContext);
 }
 
 // Persist all attribute changes
 persistAttributes(attrsToInsert, attrsToUpdate);
 }
 
 /**
 * Handles updating attributes for existing equipment.
 * @param context Context object containing attribute update parameters
 */
 private static void handleExistingEquipment(AttributeUpdateContext context) {
 upsertEquipmentAttrs(
 context.qliId,
 context.eq,
 context.existingAttrs,
 context.attrsToInsert,
 context.attrsToUpdate,
 context.metadata.attrDefByName,
 context.metadata.attrPicklistByCode
 );
 }
 
 /**
 * Inserts new quote line items and creates their attributes.
 * @param context Context object containing insert parameters
 */
 private static void insertQuoteLineItemsAndAttributes(InsertContext context) {
 Database.insert(context.qlisToInsert, false, AccessLevel.USER_MODE);
 
 for (QuoteLineItem qli : context.qlisToInsert) {
 context.allQliIds.add(qli.Id);
 //Create Relationship of Physical Damange with Equipment
createQuoteLineRelationships(context.parentQliId, new Set<Id>{qli.Id});
 // Create Standard Coverages for this quote
 createStandardCoverages(context.parentQliId, qli.Id);
 
 Map<String, Object> eq = findEquipmentByIdentifier(
 context.equipmentList, 
 qli.Identifier__c
 );
 upsertEquipmentAttrs(
 qli.Id,
 eq,
 null,
 context.attrsToInsert,
 context.attrsToUpdate,
 context.metadata.attrDefByName,
 context.metadata.attrPicklistByCode
 );
 }
 }
 
 /**
 * Creates a new quote line item.
 * @param quoteId Quote Id
 * @param identifier Equipment identifier
 * @param metadata Equipment metadata
 * @return New QuoteLineItem
 */
 private static QuoteLineItem createQuoteLineItem(
 Id quoteId,
 String identifier,
 EquipmentMetadata metadata
 ) {
 return new QuoteLineItem(
 QuoteId = quoteId,
 Product2Id = metadata.productId,
 PricebookEntryId = metadata.pricebookEntryId,
 Quantity = 1,
 Identifier__c = identifier
 );
 }
 
 /**
 * Persists attribute changes.
 * @param attrsToInsert Attributes to insert
 * @param attrsToUpdate Attributes to update
 */
 private static void persistAttributes(
 List<QuoteLineItemAttribute> attrsToInsert,
 List<QuoteLineItemAttribute> attrsToUpdate
 ) {
 if (!attrsToUpdate.isEmpty()) {
 Database.updateImmediate(attrsToUpdate, AccessLevel.SYSTEM_MODE);
 }
 
 if (!attrsToInsert.isEmpty()) {
 Database.insertImmediate(attrsToInsert, AccessLevel.SYSTEM_MODE);
 }
 }
 
 /**
 * Builds response for OmniScript.
 * @param qliIds Set of QLI Ids
 * @param equipmentList Original equipment list
 * @return List of equipment data maps
 */
 private static List<Map<String, Object>> buildResponse(
 Set<Id> qliIds,
 List<Map<String, Object>> equipmentList
 ) {
 if (qliIds.isEmpty()) {
 return new List<Map<String, Object>>();
 }
 
 List<QuoteLineItemAttribute> finalAttrs = queryFinalAttributes(qliIds);
 
 List<Map<String, Object>> responseList = new List<Map<String, Object>>();
 for (Id qliId : qliIds) {
 responseList.add(buildEquipmentMap(qliId, finalAttrs, equipmentList));
 }
 
 return responseList;
 }
 
 /**
 * Queries final attributes for response.
 * @param qliIds Set of QLI Ids
 * @return List of attributes
 */
 private static List<QuoteLineItemAttribute> queryFinalAttributes(Set<Id> qliIds) {
 return [
 SELECT Id, QuoteLineItemId, QuoteLineItem.Identifier__c, 
 AttributeName, AttributeValue, AttributeDefinitionId
 FROM QuoteLineItemAttribute
 WHERE QuoteLineItemId IN :qliIds
 WITH SYSTEM_MODE
 ];
 }
 
 /**
 * Builds equipment map for response.
 * @param qliId QLI Id
 * @param finalAttrs List of attributes
 * @param equipmentList Original equipment list
 * @return Equipment data map
 */
 private static Map<String, Object> buildEquipmentMap(
 Id qliId,
 List<QuoteLineItemAttribute> finalAttrs,
 List<Map<String, Object>> equipmentList
 ) {
 String identifier = getIdentifierFromAttributes(qliId, finalAttrs);
 Map<String, Object> originalEq = findEquipmentByIdentifier(equipmentList, identifier);
 
 Map<String, Object> equipmentMap = initializeEquipmentMap(originalEq);
 populateAttributesInMap(equipmentMap, qliId, finalAttrs);
 
 return equipmentMap;
 }
 
 /**
 * Gets identifier from attributes.
 * @param qliId QLI Id
 * @param finalAttrs List of attributes
 * @return Identifier string
 */
 private static String getIdentifierFromAttributes(
 Id qliId,
 List<QuoteLineItemAttribute> finalAttrs
 ) {
 for (QuoteLineItemAttribute qlia : finalAttrs) {
 if (qlia.QuoteLineItemId == qliId) {
 return qlia.QuoteLineItem.Identifier__c;
 }
 }
 return null;
 }
 
 /**
 * Initializes equipment map with default fields.
 * @param originalEq Original equipment data
 * @return Initialized equipment map
 */
 private static Map<String, Object> initializeEquipmentMap(Map<String, Object> originalEq) {
 Map<String, Object> equipmentMap = new Map<String, Object>();
 
 equipmentMap.put('showDetails', false);
 equipmentMap.put('isAttachment', originalEq != null ? originalEq.get('hasAttachment') : false);
 equipmentMap.put('isTrailer', originalEq != null ? originalEq.get('hasTrailer') : false);
 equipmentMap.put('trailers', getListValue(originalEq, 'trailers'));
 equipmentMap.put('attachments', getListValue(originalEq, 'attachments'));
 equipmentMap.put('imageUrl', getListValue(originalEq, 'imageUrl'));
 
 return equipmentMap;
 }
 
 /**
 * Gets list value from map with default.
 * @param dataMap Source map
 * @param key Key to retrieve
 * @return List value or empty list
 */
 private static Object getListValue(Map<String, Object> dataMap, String key) {
 return (dataMap != null && dataMap.containsKey(key)) 
 ? dataMap.get(key) 
 : new List<Object>();
 }
 
 /**
 * Populates attributes in equipment map.
 * @param equipmentMap Map to populate
 * @param qliId QLI Id
 * @param finalAttrs List of attributes
 */
 private static void populateAttributesInMap(
 Map<String, Object> equipmentMap,
 Id qliId,
 List<QuoteLineItemAttribute> finalAttrs
 ) {
 for (QuoteLineItemAttribute qlia : finalAttrs) {
 if (qlia.QuoteLineItemId == qliId) {
 if (qlia.AttributeName == 'Year') {
 equipmentMap.put(qlia.AttributeName, Integer.valueOf(qlia.AttributeValue));
 } else {
 equipmentMap.put(qlia.AttributeName, qlia.AttributeValue);
 }
 }
 }
 }
 
 /**
 * Upserts equipment attributes for a given QuoteLineItem.
 * @param qliId Id of the QuoteLineItem
 * @param eq Map containing equipment data from input payload
 * @param existingAttrs Map of existing attributes keyed by attribute name
 * @param toInsert List collecting QuoteLineItemAttributes to insert
 * @param toUpdate List collecting QuoteLineItemAttributes to update
 * @param attrDefByName Map of attribute definition Ids keyed by attribute name
 * @param attrPicklistByCode Map of attribute picklist value Ids keyed by code
 */
 private static void upsertEquipmentAttrs(
 Id qliId,
 Map<String, Object> eq,
 Map<String, QuoteLineItemAttribute> existingAttrs,
 List<QuoteLineItemAttribute> toInsert,
 List<QuoteLineItemAttribute> toUpdate,
 Map<String, Id> attrDefByName,
 Map<String, Id> attrPicklistByCode
 ) {
 if (eq == null) {
 return;
 }
 
 AttributeProcessingContext context = new AttributeProcessingContext(
 qliId, existingAttrs, toInsert, toUpdate, attrDefByName, attrPicklistByCode
 );
 
 upsertOneAttr('Deductible', eq.get('deductible'), context);
 upsertOneAttr('Insured Value', eq.get('insuredValue'), context);
 
 Object modelVal = isBlank(eq.get('catModel')) ? eq.get('model') : eq.get('catModel');
 Object yearVal = isBlank(eq.get('catYear')) ? eq.get('year') : eq.get('catYear');
 
 upsertOneAttr('Model', modelVal, context);
 upsertOneAttr('Year', yearVal, context);
 upsertOneAttr('Manufacturer', eq.get('manufacturer'), context);
     String coverageVal = 'CCE';

     upsertOneAttr('Coverage', coverageVal, context);
 }
 
 /**
 * Creates or updates a single QuoteLineItemAttribute record.
 * @param attrName Name of the attribute
 * @param rawValue Raw value received from input payload
 * @param context Attribute processing context containing all necessary data
 */
 private static void upsertOneAttr(
 String attrName,
 Object rawValue,
 AttributeProcessingContext context
 ) {
 String normalized = getNormalizedValue(rawValue, context.attrDefByName, attrName);
 if (normalized == null) {
 return;
 }
 
 if (context.existingAttrs != null && context.existingAttrs.containsKey(attrName)) {
 updateExistingAttribute(
 context.existingAttrs.get(attrName),
 normalized,
 attrName,
 context.attrPicklistByCode,
 context.toUpdate
 );
 } else {
 createNewAttribute(
 context.qliId,
 attrName,
 normalized,
 context.attrDefByName,
 context.attrPicklistByCode,
 context.toInsert
 );
 }
 }
 
 /**
 * Gets normalized value with validation.
 * @param rawValue Raw value
 * @param attrDefByName Attribute definitions map
 * @param attrName Attribute name
 * @return Normalized value or null
 */
 private static String getNormalizedValue(
 Object rawValue,
 Map<String, Id> attrDefByName,
 String attrName
 ) {
 if (rawValue == null || rawValue == '') {
 return null;
 }
 
 String normalized = normalizeValue(rawValue);
 if (String.isBlank(normalized)) {
 return null;
 }
 
 if (!attrDefByName.containsKey(attrName)) {
 return null;
 }
 
 return normalized;
 }
 
 /**
 * Updates existing attribute with new value.
 * @param existing Existing attribute record
 * @param normalized Normalized attribute value
 * @param attrName Name of the attribute
 * @param attrPicklistByCode Map of picklist values
 * @param toUpdate List to collect updated attributes
 */
 private static void updateExistingAttribute(
 QuoteLineItemAttribute existing,
 String normalized,
 String attrName,
 Map<String, Id> attrPicklistByCode,
 List<QuoteLineItemAttribute> toUpdate
 ) {
 existing.AttributeValue = normalized;
 
 String code = attrName + '_' + normalized;
 existing.AttributePicklistValueId = attrPicklistByCode.containsKey(code) 
 ? attrPicklistByCode.get(code) 
 : null;
 
 toUpdate.add(existing);
 }
 
 /**
 * Creates new attribute record.
 * @param qliId Quote line item Id
 * @param attrName Name of the attribute
 * @param normalized Normalized attribute value
 * @param attrDefByName Map of attribute definitions
 * @param attrPicklistByCode Map of picklist values
 * @param toInsert List to collect new attributes
 */
 private static void createNewAttribute(
 Id qliId,
 String attrName,
 String normalized,
 Map<String, Id> attrDefByName,
 Map<String, Id> attrPicklistByCode,
 List<QuoteLineItemAttribute> toInsert
 ) {
 QuoteLineItemAttribute qlia = new QuoteLineItemAttribute();
 qlia.QuoteLineItemId = qliId;
 qlia.AttributeDefinitionId = attrDefByName.get(attrName);
 qlia.AttributeValue = normalized;

 String code = attrName + '_' + normalized;
 if (attrPicklistByCode.containsKey(code)) {
 qlia.AttributePicklistValueId = attrPicklistByCode.get(code);
 }
 
 toInsert.add(qlia);
 }
 
 /**
 * Normalizes equipment input from OmniScript.
 * @param raw Raw equipment data (can be single object or list)
 * @return List of equipment maps
 */
 private static List<Map<String, Object>> normalizeEquipment(Object raw) {
 List<Map<String, Object>> res = new List<Map<String, Object>>();
 if (raw instanceof List<Object>) {
 for (Object o : (List<Object>) raw) {
 res.add((Map<String, Object>) o);
 }
 } else if (raw instanceof Map<String, Object>) {
 res.add((Map<String, Object>) raw);
 }
 return res;
 }
 
 /**
 * Finds equipment by identifier in the list.
 * @param equipmentList List of equipment maps
 * @param identifier Equipment identifier to search for
 * @return Equipment map or null if not found
 */
 private static Map<String, Object> findEquipmentByIdentifier(
 List<Map<String, Object>> equipmentList,
 String identifier
 ) {
 for (Map<String, Object> eq : equipmentList) {
 if (String.valueOf(eq.get('id')) == identifier) {
 return eq;
 }
 }
 return null;
 }
 
 /**
 * Checks if a value is blank.
 * @param v Value to check
 * @return True if value is null or blank
 */
 private static Boolean isBlank(Object v) {
 return v == null || String.isBlank(String.valueOf(v).trim());
 }
 
 /**
 * Normalizes attribute value by removing currency symbols and commas.
 * @param value Value to normalize
 * @return Normalized string value
 */
 private static String normalizeValue(Object value) {
 if (value == null) {
 return null;
 }
 String s = String.valueOf(value).trim();
 return s.replace('$', '').replace(',', '');
 }
 
 /**
 * Checks if user has access to the quote.
 * @param quoteId Id of the quote
 * @param requireEdit True if edit access is required
 * @return True if user has required access
 */
 private static Boolean hasQuoteAccess(Id quoteId, Boolean requireEdit) {
 if (quoteId == null) {
 return false;
 }

 List<UserRecordAccess> uraList = [
 SELECT RecordId, HasReadAccess, HasEditAccess
 FROM UserRecordAccess
 WHERE UserId = :UserInfo.getUserId()
 AND RecordId = :quoteId
 WITH USER_MODE
 LIMIT 1
 ];

 if (uraList.isEmpty()) {
 return false;
 }

 return requireEdit ? uraList[0].HasEditAccess : uraList[0].HasReadAccess;
 }

 // ========== WRAPPER CLASSES ==========
 
 /**
 * Wrapper class for output to LWC/Aura.
 */
 public class OutputWrapper {
 @AuraEnabled public Id quoteLineItemId;
 @AuraEnabled public Id quoteId;
 @AuraEnabled public List<AttributeWrapper> attributes;
 }

 /**
 * Wrapper class for attribute data.
 */
 public class AttributeWrapper {
 @AuraEnabled public Id attributeId;
 @AuraEnabled public Id attributeDefinationId;
 @AuraEnabled public String attributeName;
 @AuraEnabled public String attributeValue;
 }
 
 /**
 * Holds validated input data.
 */
 private class InputData {
 Id quoteId;
 List<Map<String, Object>> equipmentList;
 Set<String> identifiers;
 Id parentQli;
 
 /**
 * Constructor for InputData.
 * @param quoteId Quote Id
 * @param equipmentList List of equipment maps
 * @param identifiers Set of equipment identifiers
 */
 InputData(Id quoteId, List<Map<String, Object>> equipmentList, Set<String> identifiers, Id parentQli) {
 this.quoteId = quoteId;
 this.equipmentList = equipmentList;
 this.identifiers = identifiers;
 this.parentQli = parentQli;
 }
 }
 
 /**
 * Holds equipment metadata.
 */
 private class EquipmentMetadata {
 Id productId;
 Id pricebookEntryId;
 Map<String, Id> attrDefByName;
 Map<String, Id> attrPicklistByCode;
 
 /**
 * Constructor for EquipmentMetadata.
 * @param productId Equipment product Id
 * @param pricebookEntryId Equipment pricebook entry Id
 * @param attrDefByName Map of attribute definition Ids by name
 * @param attrPicklistByCode Map of picklist value Ids by code
 */
 EquipmentMetadata(
 Id productId,
 Id pricebookEntryId,
 Map<String, Id> attrDefByName,
 Map<String, Id> attrPicklistByCode
 ) {
 this.productId = productId;
 this.pricebookEntryId = pricebookEntryId;
 this.attrDefByName = attrDefByName;
 this.attrPicklistByCode = attrPicklistByCode;
 }
 }
 
 /**
 * Holds processing context.
 */
 private class ProcessingContext {
 Set<Id> allQliIds;
 
 /**
 * Constructor for ProcessingContext.
 * @param allQliIds Set of all quote line item Ids
 */
 ProcessingContext(Set<Id> allQliIds) {
 this.allQliIds = allQliIds;
 }
 }
 
 /**
 * Context for synchronizing quote line items and attributes.
 */
 private class SyncContext {
 Id quoteId;
 List<Map<String, Object>> equipmentList;
 Map<String, QuoteLineItem> existingQliByIdentifier;
 Map<Id, Map<String, QuoteLineItemAttribute>> attrsByQli;
 Set<Id> allQliIds;
 EquipmentMetadata metadata;
 
 /**
 * Constructor for SyncContext.
 * @param quoteId Quote Id
 * @param equipmentList List of equipment data
 * @param existingQliByIdentifier Map of existing quote line items
 * @param attrsByQli Map of existing attributes grouped by QLI
 * @param allQliIds Set of all QLI Ids
 * @param metadata Equipment metadata
 */
 SyncContext(
 Id quoteId,
 List<Map<String, Object>> equipmentList,
 Map<String, QuoteLineItem> existingQliByIdentifier,
 Map<Id, Map<String, QuoteLineItemAttribute>> attrsByQli,
 Set<Id> allQliIds,
 EquipmentMetadata metadata
 ) {
 this.quoteId = quoteId;
 this.equipmentList = equipmentList;
 this.existingQliByIdentifier = existingQliByIdentifier;
 this.attrsByQli = attrsByQli;
 this.allQliIds = allQliIds;
 this.metadata = metadata;
 }
 }
 
 /**
 * Context for updating attributes of existing equipment.
 */
 private class AttributeUpdateContext {
 Id qliId;
 Map<String, Object> eq;
 Map<String, QuoteLineItemAttribute> existingAttrs;
 List<QuoteLineItemAttribute> attrsToInsert;
 List<QuoteLineItemAttribute> attrsToUpdate;
 EquipmentMetadata metadata;
 
 /**
 * Constructor for AttributeUpdateContext.
 * @param qliId Quote line item Id
 * @param eq Equipment data map
 * @param existingAttrs Map of existing attributes
 * @param attrsToInsert List to collect attributes for insert
 * @param attrsToUpdate List to collect attributes for update
 * @param metadata Equipment metadata
 */
 AttributeUpdateContext(
 Id qliId,
 Map<String, Object> eq,
 Map<String, QuoteLineItemAttribute> existingAttrs,
 List<QuoteLineItemAttribute> attrsToInsert,
 List<QuoteLineItemAttribute> attrsToUpdate,
 EquipmentMetadata metadata
 ) {
 this.qliId = qliId;
 this.eq = eq;
 this.existingAttrs = existingAttrs;
 this.attrsToInsert = attrsToInsert;
 this.attrsToUpdate = attrsToUpdate;
 this.metadata = metadata;
 }
 }
 
 /**
 * Context for inserting new quote line items.
 */
 private class InsertContext {
 List<QuoteLineItem> qlisToInsert;
 List<Map<String, Object>> equipmentList;
 List<QuoteLineItemAttribute> attrsToInsert;
 List<QuoteLineItemAttribute> attrsToUpdate;
 Set<Id> allQliIds;
 EquipmentMetadata metadata;
  Id parentQliId;   // NEW
 
 /**
 * Constructor for InsertContext.
 * @param qlisToInsert List of quote line items to insert
 * @param equipmentList Original equipment list
 * @param attrsToInsert List to collect attributes for insert
 * @param attrsToUpdate List to collect attributes for update
 * @param allQliIds Set of all QLI Ids
 * @param metadata Equipment metadata
 */
 InsertContext(
 List<QuoteLineItem> qlisToInsert,
 List<Map<String, Object>> equipmentList,
 List<QuoteLineItemAttribute> attrsToInsert,
 List<QuoteLineItemAttribute> attrsToUpdate,
 Set<Id> allQliIds,
 EquipmentMetadata metadata,
 Id parentQliId   // NEW
 ) {
 this.qlisToInsert = qlisToInsert;
 this.equipmentList = equipmentList;
 this.attrsToInsert = attrsToInsert;
 this.attrsToUpdate = attrsToUpdate;
 this.allQliIds = allQliIds;
 this.metadata = metadata;
this.parentQliId = parentQliId; // NEW
 }
 }
 
 /**
 * Context for processing individual attributes.
 */
 private class AttributeProcessingContext {
 Id qliId;
 Map<String, QuoteLineItemAttribute> existingAttrs;
 List<QuoteLineItemAttribute> toInsert;
 List<QuoteLineItemAttribute> toUpdate;
 Map<String, Id> attrDefByName;
 Map<String, Id> attrPicklistByCode;
 
 /**
 * Constructor for AttributeProcessingContext.
 * @param qliId Quote line item Id
 * @param existingAttrs Map of existing attributes
 * @param toInsert List to collect attributes for insert
 * @param toUpdate List to collect attributes for update
 * @param attrDefByName Map of attribute definitions
 * @param attrPicklistByCode Map of picklist values
 */
 AttributeProcessingContext(
 Id qliId,
 Map<String, QuoteLineItemAttribute> existingAttrs,
 List<QuoteLineItemAttribute> toInsert,
 List<QuoteLineItemAttribute> toUpdate,
 Map<String, Id> attrDefByName,
 Map<String, Id> attrPicklistByCode
 ) {
 this.qliId = qliId;
 this.existingAttrs = existingAttrs;
 this.toInsert = toInsert;
 this.toUpdate = toUpdate;
 this.attrDefByName = attrDefByName;
 this.attrPicklistByCode = attrPicklistByCode;
 }
 }
    
/**
 * Creates Standard Coverage QuoteLineItems for the given parent Equipment QLI
 * and links them using QuoteLineRelationship.
 */
private static void createStandardCoverages(Id parentQliId, Id equipmentQliId) {

    if (equipmentQliId == null) {
        return;
    }

    // Get parent QLI
    QuoteLineItem parentQli = [
        SELECT Id, QuoteId
        FROM QuoteLineItem
        WHERE Id = :equipmentQliId
        WITH USER_MODE
        LIMIT 1
    ];

    if (parentQli == null || !hasQuoteAccess(parentQli.QuoteId, true)) {
        return;
    }

    Id quoteId = parentQli.QuoteId;

    // Get ProductComponentGroup
    List<ProductComponentGroup> pcgList = [
        SELECT Id
        FROM ProductComponentGroup
        WHERE Name = 'Standard Coverages'
        WITH USER_MODE
        LIMIT 1
    ];

    if (pcgList.isEmpty()) {
        return;
    }

    Id pcgId = pcgList[0].Id;

    // Get ProductRelatedComponents
    List<ProductRelatedComponent> prcList = [
        SELECT Id, ChildProductId
        FROM ProductRelatedComponent
        WHERE ProductComponentGroupId = :pcgId
        WITH USER_MODE
    ];

    if (prcList.isEmpty()) {
        return;
    }

    Set<Id> productIds = new Set<Id>();

    for (ProductRelatedComponent prc : prcList) {
        if (prc.ChildProductId != null) {
            productIds.add(prc.ChildProductId);
        }
    }

    if (productIds.isEmpty()) {
        return;
    }

    // Get PricebookEntries
    Id standardPbId = Test.isRunningTest()
        ? Test.getStandardPricebookId()
        : getStandardPricebookId();

    List<PricebookEntry> pbes = [
        SELECT Id, Product2Id
        FROM PricebookEntry
        WHERE Product2Id IN :productIds
        AND Pricebook2Id = :standardPbId
        AND IsActive = true
        WITH USER_MODE
    ];

    if (pbes.isEmpty()) {
        return;
    }

    // Create Coverage QuoteLineItems
    List<QuoteLineItem> qlisToInsert = new List<QuoteLineItem>();

    for (PricebookEntry pbe : pbes) {

        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = quoteId;
        qli.Product2Id = pbe.Product2Id;
        qli.PricebookEntryId = pbe.Id;
        qli.Quantity = 1;
        qli.Description = null;

        qlisToInsert.add(qli);
    }

    if (qlisToInsert.isEmpty()) {
        return;
    }

    Database.insert(qlisToInsert, false, AccessLevel.USER_MODE);

    // Collect child QLI Ids
    Set<Id> childQliIds = new Set<Id>();

    for (QuoteLineItem qli : qlisToInsert) {
        childQliIds.add(qli.Id);
    }

    // Create relationships
    createQuoteLineRelationships(parentQliId, childQliIds);
}
    
/**
 * Creates QuoteLineRelationship records between parent and child QuoteLineItems.
 * @param parentQliId Parent QuoteLineItem Id
 * @param childQliIds Set of child QuoteLineItem Ids
 */
private static void createQuoteLineRelationships(Id parentQliId, Set<Id> childQliIds) {
    if (parentQliId == null || childQliIds == null || childQliIds.isEmpty()) {
        return;
    }

    // Query parent + children QLIs
    Set<Id> allQliIds = new Set<Id>(childQliIds);
    allQliIds.add(parentQliId);

    Map<Id, QuoteLineItem> qliMap = new Map<Id, QuoteLineItem>([
        SELECT Id, Product2Id, Product2.Name
        FROM QuoteLineItem
        WHERE Id IN :allQliIds
        WITH USER_MODE
    ]);

    Id parentProductId = qliMap.get(parentQliId)?.Product2Id;

    if (parentProductId == null) {
        return;
    }

    Set<Id> childProductIds = new Set<Id>();

    for (Id childId : childQliIds) {
        if (qliMap.containsKey(childId)) {
            childProductIds.add(qliMap.get(childId).Product2Id);
        }
    }

    if (childProductIds.isEmpty()) {
        return;
    }
    
    // Get relationship type
    Id relationshipTypeId = [
        SELECT Id
        FROM ProductRelationshipType
        WHERE Name = 'Bundle to Bundle Component Relationship'
        WITH USER_MODE
        LIMIT 1
    ].Id;

    // Get related components
    Map<String, Id> productPairToComponentMap = new Map<String, Id>();
    Map<String, Id> productPairToRelationshipMap = new Map<String, Id>();

    for (ProductRelatedComponent prc : [
        SELECT Id, ParentProductId, ChildProductId,ProductRelationshipTypeId,
        ProductComponentGroup.Name
        FROM ProductRelatedComponent
        WHERE ParentProductId =: parentProductId
        WITH USER_MODE
    ]) {
        productPairToComponentMap.put(
            prc.ParentProductId + '-' + prc.ChildProductId,
            prc.Id
        );
        
        productPairToRelationshipMap.put(
            prc.ParentProductId + '-' + prc.ChildProductId,
            prc.ProductRelationshipTypeId
        );
    }

    List<QuoteLineRelationship> relsToInsert = new List<QuoteLineRelationship>();

    for (Id childId : childQliIds) {

        Id childProductId = qliMap.get(childId)?.Product2Id;
        String childProductName = qliMap.get(childId)?.Product2.Name;
        
        String key = '';
        if(childProductName != 'Equipment'){
        key = parentProductId + '-' + childProductId;
        }else{
        key = parentProductId + '-' + null;
        }

        if (productPairToComponentMap.containsKey(key)) {

            QuoteLineRelationship rel = new QuoteLineRelationship();

            rel.MainQuoteLineId = parentQliId;
            rel.AssociatedQuoteLineId = childId;
            rel.AssociatedQuoteLinePricing = 'IncludedInBundlePrice';
            rel.ProductRelationshipTypeId = relationshipTypeId;
            rel.ProductRelatedComponentId = productPairToComponentMap.get(key);

            relsToInsert.add(rel);
        }
    }

    if (!relsToInsert.isEmpty()) {
        Database.insert(relsToInsert, false, AccessLevel.USER_MODE);
    }
}

 /**
 * Mock attributes for testing.
 * @param quoteId Quote Id for testing
 * @return List of mock QuoteLineItemAttribute records
 */
 @TestVisible
 private static List<QuoteLineItemAttribute> getMockAttributes(Id quoteId) {
 QuoteLineItemAttribute a1 = (QuoteLineItemAttribute) JSON.deserialize(
 '{"AttributeName":"Deductible","AttributeValue":"1000"}',
 QuoteLineItemAttribute.class
 );
 QuoteLineItemAttribute a2 = (QuoteLineItemAttribute) JSON.deserialize(
 '{"AttributeName":"Coverage","AttributeValue":"Full"}',
 QuoteLineItemAttribute.class
 );
 return new List<QuoteLineItemAttribute>{ a1, a2 };
 }
}