public with sharing class SB_Utility {
	public String getAttachment(String response)
	{
		String result = null;
		XMLDom xmlParser = new XMLDom(response);
		XMLDom.Element element = xmlParser.getElementByTagName('documentResponse');
		if(element != null)
		{
			result = element.getValue('pdfRequest');
		}
		return result;
	}
	public String getError(String response)
	{
		String result = null;
		XMLDom xmlParser = new XMLDom(response);
		XMLDom.Element rootElement = xmlParser.getElementByTagName('documentResponse');
		system.debug ('root element is: ' + rootElement);
		XMLDom.Element errorElement = null;
		if(rootElement != null)
		{
			errorElement = rootElement.getElementByTagName('Error');
			system.debug('Error response: '+errorElement);
		}
		if(errorElement != null)
		{	
			
			String errorCode = errorElement.getValue('ErrorCode');
			String errorDesc = errorElement.getValue('DisplayMessage');
			system.debug('error code = ' + errorCode);
			system.debug('error message = ' + errorDesc);
			
			if(errorCode != null && errorCode.length()>0)
			{
				result = errorCode+'-'+errorDesc;
			}
			else if (errorDesc != null && errorDesc.length()>0)
			{
				result = errorDesc;
			}
			
		}
		
		return result;
	}
}