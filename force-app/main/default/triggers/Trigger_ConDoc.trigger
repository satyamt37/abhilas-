/**====================================================================================================
* @name: Trigger_ConDoc
* @author: Toluwani Aina-Badejo
* @date: 29th September 2025
* @description: This trigger executes the configured Trigger Action Framework (TAF) actions
*               for the ContentDocument object. It delegates all processing to the TAF metadata-driven 
*               handler by calling 'MetadataTriggerHandler().run()'.
*
* Date  Modified   Modified By            Description of the update
  29 Sept 2025     Toluwani Aina-Badejo   Created
=======================================================================================================*/

trigger Trigger_ConDoc on ContentDocument (
    before insert,
    before update,
    before delete,
    after insert,
    after update,
    after delete,
    after undelete
) {
    new MetadataTriggerHandler().run();
}