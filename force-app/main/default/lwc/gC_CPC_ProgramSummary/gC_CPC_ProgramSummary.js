//CPC System Import
  import { LightningElement, api,wire } from 'lwc';
  import { CurrentPageReference } from 'lightning/navigation';
  import { NavigationMixin } from 'lightning/navigation';
  // Apex Methods
  import getData from '@salesforce/apex/GC_CPC_ProgramSummaryController.getData';
  // Labels
  import GC_CPC_ProgramSummaryTitle from '@salesforce/label/c.GC_CPC_ProgramSummaryTitle';
  import GC_CPC_ProgramSummaryViewAllButton from '@salesforce/label/c.GC_CPC_ProgramSummaryViewAllButton';
  import GC_CPC_ProgramSummaryNumber from '@salesforce/label/c.GC_CPC_ProgramSummaryNumber';
  import GC_CPC_ProgramSummaryNewOrder from '@salesforce/label/c.GC_CPC_ProgramSummaryNewOrder';
  import GC_CPC_ProgramSummaryAmmountIssued from '@salesforce/label/c.GC_CPC_ProgramSummaryAmmountIssued';
  import GC_CPC_ProgramSummaryAmmountSpent from '@salesforce/label/c.GC_CPC_ProgramSummaryAmmountSpent';
  import GC_CPC_ProgramSummaryTotalUnusedCredits from '@salesforce/label/c.GC_CPC_ProgramSummaryTotalUnusedCredits';
  import GC_CPC_ProgramSummaryTotalAmountExpiring from '@salesforce/label/c.GC_CPC_ProgramSummaryTotalAmountExpiring';
  import GC_CPC_ProgramSummaryAllTimeHelpText from '@salesforce/label/c.GC_CPC_ProgramSummaryAllTimeHelpText';
  import GC_CPC_ProgramSummaryActiveCertificatesHelpText from '@salesforce/label/c.GC_CPC_ProgramSummaryActiveCertificatesHelpText';
  import GC_CPC_ProgramSummaryNextDaysHelpText from '@salesforce/label/c.GC_CPC_ProgramSummaryNextDaysHelpText';
  import GC_CPC_ProgramSummaryCurrencyHelpText from '@salesforce/label/c.GC_CPC_ProgramSummaryCurrencyHelpText';
  import GC_CPC_ProgramSummaryNonData from '@salesforce/label/c.GC_CPC_ProgramSummaryNonData';
  import gc_CPC_NewOrderAPI from '@salesforce/label/c.gc_CPC_NewOrderAPI';
  import GC_CPC_ViewProgramAPI from '@salesforce/label/c.GC_CPC_ViewProgramAPI';
  import gc_CPC_NewOrderURL from '@salesforce/label/c.gc_CPC_NewOrderURL';

  export default class GC_CPC_ProgramSummary extends NavigationMixin(LightningElement) {
    labels = {
      GC_CPC_ProgramSummaryTitle,
      GC_CPC_ProgramSummaryViewAllButton,
      GC_CPC_ProgramSummaryNumber,
      GC_CPC_ProgramSummaryNewOrder,
      GC_CPC_ProgramSummaryAmmountIssued,
      GC_CPC_ProgramSummaryAmmountSpent,
      GC_CPC_ProgramSummaryTotalUnusedCredits,
      GC_CPC_ProgramSummaryNonData,
      GC_CPC_ProgramSummaryTotalAmountExpiring,
      GC_CPC_ProgramSummaryAllTimeHelpText,
      GC_CPC_ProgramSummaryActiveCertificatesHelpText,
      GC_CPC_ProgramSummaryNextDaysHelpText,
      GC_CPC_ProgramSummaryCurrencyHelpText
    }

    @api accountId
    @api programsData = {};
    @api noProgramNumber;

    
    /**
     * Get the Record's Id from the URL
    */
    @wire(CurrentPageReference)
    getPageReferenceParameters(currentPageReference) {
      if (currentPageReference) {
        this.urlStateParameters = currentPageReference.state;
        this.setParametersBasedOnUrl();
      }
    }

    /**
     * Set the Record's Id obteined from the URL for navigation aplications
    */
    setParametersBasedOnUrl() {
      this.accountId = this.urlStateParameters.id || null;
    }
    
    /**
     * Get all the data that is shown on the page ALSO check if the program
     * That it's being displayed has or not a program number, in case that
     * It hasn't the 'GC_CPC_ProgramSummaryNonData' label is displayed
    */
    connectedCallback(){
      this.noProgramNumber = false;
      getData({accId:this.accountId}).then(result =>{
        if(result){
          this.programsData = result;
          this.programsData.amountIssued = Number(result.amountIssued).toLocaleString(undefined, {minimumFractionDigits: 2, maximumFractionDigits: 2});
          this.programsData.amountSpent = Number(result.amountSpent).toLocaleString(undefined, {minimumFractionDigits: 2, maximumFractionDigits: 2});
          this.programsData.amountRemaining = Number(result.amountRemaining).toLocaleString(undefined, {minimumFractionDigits: 2, maximumFractionDigits: 2});
          this.programsData.amountExpiring = Number(result.amountExpiring).toLocaleString(undefined, {minimumFractionDigits: 2, maximumFractionDigits: 2});
          this.programsData.programName = this.programsData.programName.toUpperCase(undefined, {minimumFractionDigits: 2, maximumFractionDigits: 2});
          if(this.programsData.programNumber === 'N/A'){
            this.noProgramNumber = true;
          }
        }
      });
    }

    /**
     * Redirect to New Order's page when the New Order's button is clicked
    */
    onClickNewOrder(event){
      var NewOrderURL = gc_CPC_NewOrderURL;
      var progID = this.accountId;
      try{
        this[NavigationMixin.Navigate]({
          type: "comm__namedPage",
          attributes: {
            pageName: NewOrderURL
          },
          state: {
            id: progID
          }
        });
      } catch(e){
        //console.log('Navigation error: ' + e.message);
      }
    }



    /**
     * Redirect to View Program's page when the Click View All's button is clicked
    */
    onClickViewAll(event){
      this[NavigationMixin.Navigate]({
        type: 'comm__namedPage',
        attributes: {
          name: GC_CPC_ViewProgramAPI,
        }
      });
    }

  }