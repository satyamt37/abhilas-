/*<!--
- @author  CAT FI
- @date    29 FEB 2024
- @group 
-
- @description
- This class is use for API error handling  
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 29 FEB 2024     PERF (Prajakta Themdeo)           Initial Creation
-->*/

public class API_Error_Handling {
	public class ErrorWrapper{
        public Decimal code;
        public String description;
        public List<ErrDetail> details;
        public ErrorWrapper(){}
    }
    public class ErrDetail{
        public Decimal subCode;
        public String field;
        public String message;
        public ErrDetail(){}
    }
}