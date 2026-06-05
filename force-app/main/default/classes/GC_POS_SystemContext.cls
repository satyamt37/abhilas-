/** performing all dml operations in system mode, though we had all the enough permissions shared to the user we are are still having Record access issue.**/
public without sharing class GC_POS_SystemContext {
    public GC_POS_SystemContext() {

    }
    public static Sobject executeDML(Sobject obj,Boolean isUpsert, Boolean isInsert, Boolean isUpdate){
        if (obj != null){
            if(isUpsert == true){
                upsert obj;          
            }else if (isInsert == true){
                insert obj;
            }else if (isUpdate == true){
                update obj;
            }
        }
        return obj;
    } 
    public static List<Sobject> executeDML(List<Sobject> objList,Boolean isUpsert, Boolean isInsert, Boolean isUpdate){
        if (objList != null){
            if(isUpsert == true){
                upsert objList;          
            }else if (isInsert == true){
                insert objList;
            }else if (isUpdate == true){
                update objList;
            }
        }
        return objList;
    }
}