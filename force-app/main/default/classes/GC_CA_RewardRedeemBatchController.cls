public class GC_CA_RewardRedeemBatchController {
        public static String getAccounts(Account acc){
            
            return null;
        }
        public static string buildReqBody(Account acc){
            String val;
            String timev = '' + DateTime.now().getTime();
            Decimal rewardsBal = acc.Rewards_Balance__c;
            if(rewardsBal != null){
                rewardsBal =  rewardsBal.round(System.RoundingMode.DOWN);
            }
            JSONGenerator gen = JSON.createGenerator(true);
            gen.writeStartObject();
            if(acc.CCAN__c != null){
                val = acc.CCAN__c + timev;
                gen.writeObjectField('transactionId', val);
                gen.writeObjectField('cardNumber',acc.CCAN__c);
            }
            gen.writeObjectField('redemptionType', 'SHOP');
            
            gen.writeObjectField('rewardsValue', rewardsBal);
            gen.writeEndObject();
            
            System.debug('json payload\n' + gen.getAsString());
            return gen.getAsString();
        }
        
    }