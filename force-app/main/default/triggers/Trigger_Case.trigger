/**
 * @description       : 
 * @author            : Caterpilar
 * @group             : 
 * @last modified on  : 10-04-2022
 * @last modified by  : johanny.ramirez@perficient.com
**/
trigger Trigger_Case on Case (
  before insert,
  after insert,
  before update,
  after update,
  before delete,
  after delete,
  after undelete
) {
  new MetadataTriggerHandler().run();
}