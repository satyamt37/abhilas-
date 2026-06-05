import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getApplicationWithFields from '@salesforce/apex/AppIntake_Review_LWC_Controller.getApplicationWithFields';
import updateFieldValue from '@salesforce/apex/AppIntake_Review_LWC_Controller.updateFieldValue';
import markFieldVerified from '@salesforce/apex/AppIntake_Review_LWC_Controller.markFieldVerified';
import revalidateApplication from '@salesforce/apex/AppIntake_Review_LWC_Controller.revalidateApplication';
import submitForApproval from '@salesforce/apex/AppIntake_Review_LWC_Controller.submitForApproval';
import saveApprovalChecklist from '@salesforce/apex/AppIntake_Review_LWC_Controller.saveApprovalChecklist';
import submitOcaFromIntake from '@salesforce/apex/OCA_DocAI_PromptSubmitAction.submitOcaFromIntake';
import preValidateOca from '@salesforce/apex/OCA_DocAI_PromptSubmitAction.preValidateOca';

const CONFIDENCE_HIGH = 90;
const CONFIDENCE_MEDIUM = 70;
const ZOOM_STEP = 0.25;
const ZOOM_MIN = 0.5;
const ZOOM_MAX = 3;
const DEFAULT_SCALE = 1;

export default class ApplicationReview extends LightningElement {
    @api recordId;

    application;
    fields = [];
    sourceDocumentUrl;
    isLoading = false;
    validationViolations = [];
    ocaMissingFields = [];
    showOcaMissing = false;
    showApprovalModal = false;
    cbrValue = '';
    bbrValue = '';
    idvValue = '';
    retailInitValue = false;
    _wiredResult;
    _boundImageErrorHandler;

    constructor() {
        super();
        this._boundImageErrorHandler = this._handleImageError.bind(this);
    }

    renderedCallback() {
        this._attachImageErrorListeners();
    }

    // ── Document viewer state ───────────────────────────────────────────
    currentPage = 1;
    totalPages = 0;
    pdfLoading = false;
    pdfError = '';
    _scale = DEFAULT_SCALE;
    _docType = ''; // 'pdf', 'image', or 'preview'
    _loadedDocumentKey = '';
    imageUrl = '';
    imagePages = []; // array of { url, key } for multi-page display
    previewUrl = '';
    fileExtension = '';
    contentVersionId = '';
    _totalDocPages = 1;
    selectedFieldId = '';
    selectedLocation = null;
    // Multi-document state
    documents = []; // array of DocumentInfo from Apex
    activeDocNumber = 1; // 1-based document number currently previewed

    // ── Wire: fetch application + fields ────────────────────────────────

    @wire(getApplicationWithFields, { applicationId: '$recordId' })
    wiredApplication(result) {
        this._wiredResult = result;
        if (result.data) {
            this.application = result.data.application;
            this.sourceDocumentUrl = result.data.sourceDocumentUrl;
            this.previewUrl = result.data.previewUrl || '';
            this.fileExtension = result.data.fileExtension || '';
            this.contentVersionId = result.data.contentVersionId || '';
            this._totalDocPages = result.data.totalDocPages || 1;
            this.documents = (result.data.documents || []).map(d => ({
                ...d,
                label: 'Doc ' + d.docNumber,
                isActive: d.docNumber === this.activeDocNumber
            }));
            this.fields = result.data.fields.map((f) => {
                const locationData = this._parseLocationData(f);
                return {
                    ...f,
                    confidenceClass: this._getConfidenceClass(f.Confidence_Score__c),
                    confidenceLabel: this._getConfidenceLabel(f.Confidence_Score__c),
                    docLabel: f.Source_Document_Number__c ? `${f.Source_Document_Number__c}` : '',
                    locationData,
                    hasLocationData: !!locationData,
                    locateTitle: this._getLocateTitle(f),
                    isEditing: false,
                    editValue: f.Field_Value__c,
                    isModified: f.Field_Value__c !== f.Original_Value__c
                };
            });

            const documentKey = [this.sourceDocumentUrl, this.fileExtension, this.contentVersionId].join('|');
            if (this.sourceDocumentUrl && documentKey !== this._loadedDocumentKey) {
                this._loadedDocumentKey = documentKey;
                this._loadDocument();
            }
        } else if (result.error) {
            this._showError('Failed to load application data', result.error);
        }
    }

    // ── Document loading (content-type aware) ───────────────────────────

    _isImageExtension(ext) {
        return ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'svg'].includes(ext);
    }

    _isPdfExtension(ext) {
        return ext === 'pdf';
    }

    async _loadDocument() {
        if (!this.sourceDocumentUrl) return;
        this.pdfLoading = true;
        this.pdfError = '';
        this._docType = '';
        this.imageUrl = '';
        this.selectedFieldId = '';
        this.selectedLocation = null;
        this.currentPage = 1;
        this.totalPages = 0;

        try {
            // Use file extension from Apex if available
            if (this.fileExtension && this._isPdfExtension(this.fileExtension)) {
                this._showAsPdf();
                return;
            }

            if (this.fileExtension && this._isImageExtension(this.fileExtension)) {
                this._showAsImage(this.sourceDocumentUrl);
                return;
            }

            const { contentType, arrayBuffer } = await this._fetchDocument();
            await this._resolveDocType(contentType, arrayBuffer);
        } catch (error) {
            console.error('Document load error:', error);
            this._handleDocLoadFallback();
        }
    }

    async _fetchDocument() {
        const response = await fetch(this.sourceDocumentUrl, {
            credentials: 'same-origin'
        });
        if (!response.ok) {
            throw new Error(`HTTP ${response.status}: ${response.statusText}`);
        }
        const contentType = (response.headers.get('Content-Type') || '').toLowerCase();
        const arrayBuffer = await response.arrayBuffer();
        return { contentType, arrayBuffer };
    }

    async _resolveDocType(contentType, arrayBuffer) {
        const ext = this.fileExtension;
        if (contentType.includes('pdf') || this._isPdfExtension(ext)) {
            this._showAsPdf();
        } else if (contentType.includes('image/')) {
            const blob = new Blob([arrayBuffer], { type: contentType });
            this._showAsImage(URL.createObjectURL(blob));
        } else {
            this._showAsPreviewOrBlob(arrayBuffer, contentType);
        }
    }

    _showAsPdf() {
        this.imageUrl = this.previewUrl || this.sourceDocumentUrl;
        this._docType = 'pdf';
        this._loadDocumentPages();
    }

    _showAsImage(url) {
        this.imageUrl = url;
        this._docType = 'image';
        this._loadDocumentPages();
    }

    _showAsPreviewOrBlob(arrayBuffer, contentType) {
        if (this.previewUrl) {
            this.imageUrl = this.previewUrl;
            this._docType = 'preview';
        } else {
            const blob = new Blob([arrayBuffer], { type: contentType });
            this.imageUrl = URL.createObjectURL(blob);
            this._docType = 'image';
        }
        this._loadDocumentPages();
    }

    _handleDocLoadFallback() {
        if (this.previewUrl) {
            this.imageUrl = this.previewUrl;
            this._docType = 'preview';
            this.pdfError = '';
            this._loadDocumentPages();
        } else {
            this.pdfLoading = false;
            this.pdfError = 'Unable to load the document preview.';
        }
    }

    // ── Multi-page document loading ─────────────────────────────────────

    _buildRenditionUrl(rendition, pageIndex) {
        return '/sfc/servlet.shepherd/version/renditionDownload'
            + '?rendition=' + rendition
            + '&versionId=' + this.contentVersionId
            + '&operationContext=CHATTER'
            + '&page=' + pageIndex;
    }

    /**
     * Build page list with direct <img src> URLs — NO fetch().
     * Salesforce rendition URLs involve redirects & auth cookies
     * that the browser handles natively for <img src> but fetch() cannot.
     *
     * Rendition priority per page:
     *   Multi-page PDF → SVGZ  (supports &page=N for every page)
     *   Single page    → THUMB720BY480 (fast; only has page 0)
     *   onerror chain  → SVGZ → THUMB720BY480 → THUMB240BY180
     */
    _loadDocumentPages() {
        console.log('[DocViewer] _loadDocumentPages  totalDocPages=' + this._totalDocPages
            + '  cvId=' + this.contentVersionId
            + '  previewUrl=' + (this.previewUrl ? 'yes' : 'no'));

        if (!this.contentVersionId && !this.previewUrl) {
            this._setFallbackSinglePage();
            return;
        }

        const pageCount = Math.max(this._totalDocPages, 1);
        // For multi-page, start with SVGZ; for single page use THUMB720BY480
        const rendition = pageCount > 1 ? 'SVGZ' : 'THUMB720BY480';
        const pages = [];
        for (let i = 0; i < pageCount; i++) {
            pages.push({
                url: this._buildRenditionUrl(rendition, i),
                key: 'page-' + i,
                pageNum: i + 1
            });
        }
        console.log('[DocViewer] Built ' + pages.length + ' page URLs  rendition=' + rendition);

        this.imagePages = pages;
        this.totalPages = pages.length;
        this.currentPage = 1;
        this.pdfLoading = false;
    }

    /**
     * Called from <img onerror={handleImageError}> in the template.
     * Cycles through rendition types: SVGZ → THUMB720BY480 → THUMB240BY180
     */
    _handleImageError(event) {
        const img = event.target;
        const src = img.getAttribute('src') || '';
        const pageWrapper = img.closest('[data-page]');
        const pageNum = pageWrapper ? pageWrapper.dataset.page : '?';
        const pageIndex = Number.parseInt(pageNum, 10) - 1;

        if (src.includes('rendition=SVGZ')) {
            console.warn('[DocViewer] SVGZ failed page ' + pageNum + ' → trying THUMB720BY480');
            img.src = this._buildRenditionUrl('THUMB720BY480', pageIndex);
        } else if (src.includes('rendition=THUMB720BY480')) {
            console.warn('[DocViewer] THUMB720BY480 failed page ' + pageNum + ' → trying THUMB240BY180');
            img.src = this._buildRenditionUrl('THUMB240BY180', pageIndex);
        } else {
            console.error('[DocViewer] All renditions exhausted for page ' + pageNum);
            img.alt = 'Page ' + pageNum + ' could not be rendered';
            img.style.minHeight = '100px';
            img.style.background = '#f3f3f3';
            img.style.display = 'flex';
        }
    }

    _setFallbackSinglePage() {
        const url = this.previewUrl
            ? this.previewUrl + '&page=0'
            : this.imageUrl || this.sourceDocumentUrl;
        this.imagePages = [{ url, key: 'page-0', pageNum: 1 }];
        this.totalPages = 1;
        this.currentPage = 1;
        this.pdfLoading = false;
    }

    _attachImageErrorListeners() {
        const imgs = this.template.querySelectorAll('img.document-image');
        imgs.forEach(img => {
            if (!img.dataset.errorBound) {
                img.dataset.errorBound = 'true';
                img.addEventListener('error', this._boundImageErrorHandler);
            }
        });
    }

    disconnectedCallback() {
        const imgs = this.template.querySelectorAll('img.document-image');
        imgs.forEach(img => {
            img.removeEventListener('error', this._boundImageErrorHandler);
        });
    }

    // ── Multi-document switching ────────────────────────────────────────

    get hasMultipleDocuments() {
        return this.documents.length > 1;
    }

    get documentTabs() {
        return this.documents.map(d => ({
            ...d,
            isActive: d.docNumber === this.activeDocNumber,
            tabClass: 'doc-tab' + (d.docNumber === this.activeDocNumber ? ' doc-tab-active' : '')
        }));
    }

    handleDocTabClick(event) {
        const docNum = parseInt(event.currentTarget.dataset.doc, 10);
        if (docNum === this.activeDocNumber) return;
        this.activeDocNumber = docNum;
        // Update documents active state
        this.documents = this.documents.map(d => ({
            ...d,
            isActive: d.docNumber === docNum
        }));
        // Switch preview to the selected document
        const doc = this.documents.find(d => d.docNumber === docNum);
        if (doc) {
            this.sourceDocumentUrl = doc.downloadUrl;
            this.previewUrl = doc.previewUrl || '';
            this.fileExtension = doc.fileExtension || '';
            this.contentVersionId = doc.contentVersionId || '';
            this._totalDocPages = 1; // Reset — will be resolved on load
            this._loadedDocumentKey = '';
            this._scale = DEFAULT_SCALE;
            this._loadDocument();
        }
    }

    handleDocBadgeClick(event) {
        const docNum = parseInt(event.currentTarget.dataset.doc, 10);
        if (docNum && docNum !== this.activeDocNumber) {
            this.activeDocNumber = docNum;
            this.documents = this.documents.map(d => ({
                ...d,
                isActive: d.docNumber === docNum
            }));
            const doc = this.documents.find(d => d.docNumber === docNum);
            if (doc) {
                this.sourceDocumentUrl = doc.downloadUrl;
                this.previewUrl = doc.previewUrl || '';
                this.fileExtension = doc.fileExtension || '';
                this.contentVersionId = doc.contentVersionId || '';
                this._totalDocPages = 1;
                this._loadedDocumentKey = '';
                this._scale = DEFAULT_SCALE;
                this._loadDocument();
            }
        }
    }

    // ── PDF navigation handlers ─────────────────────────────────────────

    handlePrevPage() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this._scrollToImagePage(this.currentPage);
        }
    }

    handleNextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this._scrollToImagePage(this.currentPage);
        }
    }

    _scrollToImagePage(pageNum) {
        const pageEl = this.template.querySelector(`[data-page="${pageNum}"]`);
        if (pageEl) {
            pageEl.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }
    }

    handleZoomIn() {
        if (this._scale < ZOOM_MAX) {
            this._scale = Math.min(this._scale + ZOOM_STEP, ZOOM_MAX);
        }
    }

    handleZoomOut() {
        if (this._scale > ZOOM_MIN) {
            this._scale = Math.max(this._scale - ZOOM_STEP, ZOOM_MIN);
        }
    }

    handleZoomReset() {
        this._scale = DEFAULT_SCALE;
    }

    async handleLocateField(event) {
        const fieldId = event.currentTarget.dataset.id;
        const field = this.fields.find((item) => item.Id === fieldId);
        if (!field?.locationData) {
            this._showWarning('No location data is available for this field.');
            return;
        }

        this.selectedFieldId = fieldId;
        this.selectedLocation = field.locationData;

        if (field.locationData.page) {
            this.currentPage = Math.min(field.locationData.page, Math.max(this.totalPages, 1));
        }

        this._scrollToImagePage(this.currentPage);
    }

    handleRetryPdf() {
        this.pdfError = '';
        this._docType = '';
        this.imageUrl = '';
        this._loadDocument();
    }

    // ── Document viewer computed properties ─────────────────────────────

    get hasPdfDoc() {
        return this.isDocTypePdf && this.imagePages.length > 0;
    }

    get isDocTypePdf() {
        return this._docType === 'pdf';
    }

    get isDocTypeImage() {
        return this._docType === 'image' || this._docType === 'preview' || this._docType === 'pdf';
    }

    get hasDocument() {
        return this.imagePages.length > 0;
    }

    get displayedImagePages() {
        return this.imagePages.map((page) => ({
            ...page,
            showOverlay: this._shouldShowOverlayForPage(page.pageNum),
            overlayStyle: this._getOverlayStyle(this.selectedLocation)
        }));
    }

    get pageCountLabel() {
        if (this.totalPages === 1) return '1 page';
        return `${this.totalPages} pages`;
    }

    get imageWidthStyle() {
        return `width: ${Math.round(this._scale * 100)}%; max-width: none;`;
    }

    get hasMultiplePages() {
        return this.totalPages > 1;
    }

    get isPrevDisabled() {
        return this.currentPage <= 1;
    }

    get isNextDisabled() {
        return this.currentPage >= this.totalPages;
    }

    get zoomPercent() {
        return Math.round(this._scale * 100) + '%';
    }

    // ── Computed properties ─────────────────────────────────────────────

    get hasApplication() {
        return !!this.application;
    }

    get hasFields() {
        return this.fields.length > 0;
    }

    get hasViolations() {
        return this.validationViolations.length > 0;
    }

    get statusVariant() {
        const status = this.application?.Status__c;
        const map = {
            Approved: 'success',
            'Ready for Review': 'success',
            'In Approval': 'warning',
            'Pending Validation': 'warning',
            'OCR Processing': 'warning',
            Rejected: 'error',
            'Pending Customer Response': 'error'
        };
        return map[status] || 'default';
    }

    get confidencePercent() {
        const score = this.application?.OCR_Confidence_Score__c;
        if (score == null) return 'N/A';
        const num = Number(score);
        return Number.isNaN(num) ? 'N/A' : num.toFixed(1) + '%';
    }

    get confidenceBadgeClass() {
        const score = this.application?.OCR_Confidence_Score__c;
        if (score >= CONFIDENCE_HIGH) return 'confidence-badge confidence-high';
        if (score >= CONFIDENCE_MEDIUM) return 'confidence-badge confidence-medium';
        return 'confidence-badge confidence-low';
    }

    get canRevalidate() {
        const status = this.application?.Status__c;
        return (
            status === 'Ready for Review' ||
            status === 'Pending Validation' ||
            status === 'Rejected' ||
            status === 'Pending Customer Response'
        );
    }

    get canSubmitForApproval() {
        return this.application?.Status__c === 'Ready for Review';
    }

    get isReadOnly() {
        const status = this.application?.Status__c;
        return status === 'In Approval' || status === 'Approved';
    }

    // ── Event handlers ──────────────────────────────────────────────────

    handleEditClick(event) {
        const fieldId = event.currentTarget.dataset.id;
        this.fields = this.fields.map((f) => ({
            ...f,
            isEditing: f.Id === fieldId ? true : f.isEditing
        }));
    }

    handleEditChange(event) {
        const fieldId = event.currentTarget.dataset.id;
        const newVal = event.detail.value;
        this.fields = this.fields.map((f) => ({
            ...f,
            editValue: f.Id === fieldId ? newVal : f.editValue
        }));
    }

    async handleEditSave(event) {
        const fieldId = event.currentTarget.dataset.id;
        const field = this.fields.find((f) => f.Id === fieldId);
        if (!field) return;

        this.isLoading = true;
        try {
            await updateFieldValue({ fieldId, newValue: field.editValue });
            this._showSuccess('Field updated');
            await refreshApex(this._wiredResult);
        } catch (error) {
            this._showError('Failed to update field', error);
        } finally {
            this.isLoading = false;
        }
    }

    handleEditCancel(event) {
        const fieldId = event.currentTarget.dataset.id;
        this.fields = this.fields.map((f) => ({
            ...f,
            isEditing: f.Id === fieldId ? false : f.isEditing,
            editValue: f.Id === fieldId ? f.Field_Value__c : f.editValue
        }));
    }

    async handleVerifyToggle(event) {
        const fieldId = event.currentTarget.dataset.id;
        const verified = event.detail.checked;

        this.isLoading = true;
        try {
            await markFieldVerified({ fieldId, verified });
            await refreshApex(this._wiredResult);
        } catch (error) {
            this._showError('Failed to update verification', error);
        } finally {
            this.isLoading = false;
        }
    }

    async handleRevalidate() {
        this.isLoading = true;
        this.validationViolations = [];
        try {
            const result = await revalidateApplication({
                applicationId: this.recordId
            });
            if (result.passed) {
                this._showSuccess('Validation passed — application is ready for review.');
            } else {
                this.validationViolations = result.violations;
                this._showWarning(
                    `Validation found ${result.violations.length} issue(s). Status updated to: ${result.overallRejectionType === 'Hard' ? 'Rejected' : 'Pending Customer Response'}`
                );
            }
            await refreshApex(this._wiredResult);
        } catch (error) {
            this._showError('Re-validation failed', error);
        } finally {
            this.isLoading = false;
        }
    }

    async handleWhatsMissing() {
        this.isLoading = true;
        this.showOcaMissing = false;
        this.ocaMissingFields = [];
        try {
            const result = await preValidateOca({
                intakeApplicationId: this.recordId
            });

            if (result.isValid) {
                this._showSuccess('All OCA fields are valid — ready to submit.');
            } else {
                this.ocaMissingFields = result.missingFields || [];
                this.showOcaMissing = true;
            }
        } catch (error) {
            this._showError('Pre-validation failed', error);
        } finally {
            this.isLoading = false;
        }
    }

    handleDismissOcaMissing() {
        this.showOcaMissing = false;
        this.ocaMissingFields = [];
    }

    // ── Approval Checklist Modal ────────────────────────────────────

    get yesNoOptions() {
        return [
            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' }
        ];
    }

    handleCbrChange(event) { this.cbrValue = event.detail.value; }
    handleBbrChange(event) { this.bbrValue = event.detail.value; }
    handleIdvChange(event) { this.idvValue = event.detail.value; }
    handleRetailInitChange(event) { this.retailInitValue = event.target.checked; }

    handleSubmitForApproval() {
        // Open the checklist modal instead of submitting directly
        this.cbrValue = '';
        this.bbrValue = '';
        this.idvValue = '';
        this.retailInitValue = false;
        this.showApprovalModal = true;
    }

    handleApprovalCancel() {
        this.showApprovalModal = false;
    }

    async handleApprovalOk() {
        // Validate all radio groups have a selection
        if (!this.cbrValue || !this.bbrValue || !this.idvValue) {
            this._showWarning('Please select Yes or No for CBR, BBR, and IDV before proceeding.');
            return;
        }

        this.showApprovalModal = false;
        this.isLoading = true;
        try {
            // Step 0: Save checklist to Intake_Application__c
            await saveApprovalChecklist({
                applicationId: this.recordId,
                cbrApproved: this.cbrValue === 'Yes',
                bbrApproved: this.bbrValue === 'Yes',
                idvApproved: this.idvValue === 'Yes',
                retailInitApproved: this.retailInitValue
            });

            // Step 1: Map extracted fields via Prompt Builder → Submit OCA
            const ocaResult = await submitOcaFromIntake({
                intakeApplicationId: this.recordId
            });

            if (!ocaResult.isSuccess) {
                let errorMsg = `${ocaResult.errorCode}: ${ocaResult.errorMessage}`;
                if (ocaResult.validationErrors && ocaResult.validationErrors.length > 0) {
                    errorMsg = 'Validation errors:\n' + ocaResult.validationErrors.join('\n');
                }
                this._showError('OCA submission failed', {
                    body: { message: errorMsg }
                });
                return;
            }

            this._showSuccess(`OCA ${ocaResult.ocaName} created successfully.`);

            // Step 2: Submit Intake Application for approval
            await submitForApproval({ applicationId: this.recordId });
            this._showSuccess('Application submitted for approval.');

            await refreshApex(this._wiredResult);
        } catch (error) {
            this._showError('Approval submission failed', error);
        } finally {
            this.isLoading = false;
        }
    }

    // ── Helpers ─────────────────────────────────────────────────────────

    _getConfidenceClass(score) {
        if (score >= CONFIDENCE_HIGH) return 'confidence-bar confidence-high';
        if (score >= CONFIDENCE_MEDIUM) return 'confidence-bar confidence-medium';
        return 'confidence-bar confidence-low';
    }

    _getConfidenceLabel(score) {
        if (score == null) return 'N/A';
        const num = Number(score);
        return Number.isNaN(num) ? 'N/A' : num.toFixed(1) + '%';
    }

    _getLocateTitle(field) {
        if (field.Source_Page_Number__c) {
            return `Locate on page ${field.Source_Page_Number__c}`;
        }
        return 'Locate in document';
    }

    _parseLocationData(field) {
        if (!field?.Bounding_Box_JSON__c && !field?.Source_Page_Number__c) {
            return null;
        }

        let payload = {};
        if (field.Bounding_Box_JSON__c) {
            try {
                payload = JSON.parse(field.Bounding_Box_JSON__c);
            } catch (error) {
                console.warn('Unable to parse bounding box JSON:', error);
            }
        }

        const page = Number(payload.page || field.Source_Page_Number__c || 1);
        const box = this._extractBox(payload.geometry || payload);
        if (!box) {
            return { page };
        }

        return {
            page,
            left: box.left,
            top: box.top,
            width: box.width,
            height: box.height
        };
    }

    _extractBox(geometry) {
        if (!geometry || typeof geometry !== 'object') {
            return null;
        }

        const rect = this._extractRectBox(geometry);
        if (rect) {
            return rect;
        }

        const points = this._extractPoints(geometry);
        if (!points.length) {
            return null;
        }

        const xs = points.map((point) => point.x);
        const ys = points.map((point) => point.y);
        const left = Math.min(...xs);
        const top = Math.min(...ys);
        const right = Math.max(...xs);
        const bottom = Math.max(...ys);
        return {
            left,
            top,
            width: right - left,
            height: bottom - top
        };
    }

    _extractRectBox(geometry) {
        const hasRect = ['left', 'top', 'width', 'height'].every((key) => geometry[key] != null);
        if (hasRect) {
            return {
                left: Number(geometry.left),
                top: Number(geometry.top),
                width: Number(geometry.width),
                height: Number(geometry.height)
            };
        }

        const hasBounds = ['left', 'top', 'right', 'bottom'].every((key) => geometry[key] != null);
        if (hasBounds) {
            return {
                left: Number(geometry.left),
                top: Number(geometry.top),
                width: Number(geometry.right) - Number(geometry.left),
                height: Number(geometry.bottom) - Number(geometry.top)
            };
        }

        return null;
    }

    _extractPoints(geometry) {
        const pointSets = [geometry.polygon, geometry.vertices, geometry.coordinates];
        for (const pointSet of pointSets) {
            if (Array.isArray(pointSet) && pointSet.length) {
                return pointSet
                    .map((point) => ({
                        x: Number(point.x),
                        y: Number(point.y)
                    }))
                    .filter((point) => !Number.isNaN(point.x) && !Number.isNaN(point.y));
            }
        }
        return [];
    }

    _shouldShowOverlayForPage(pageNum) {
        return !!this.selectedLocation && this.selectedLocation.page === pageNum && this.selectedLocation.width != null;
    }

    _getOverlayStyle(location) {
        if (location?.width == null) {
            return '';
        }
        const left = this._toPercent(location.left);
        const top = this._toPercent(location.top);
        const width = this._toPercent(location.width);
        const height = this._toPercent(location.height);
        return `left:${left}%;top:${top}%;width:${width}%;height:${height}%;`;
    }

    _toPercent(value) {
        const numericValue = Number(value);
        if (Number.isNaN(numericValue)) {
            return 0;
        }
        return Math.max(0, Math.min(numericValue * 100, 100));
    }

    _showSuccess(message) {
        this.dispatchEvent(new ShowToastEvent({ title: 'Success', message, variant: 'success' }));
    }

    _showWarning(message) {
        this.dispatchEvent(new ShowToastEvent({ title: 'Warning', message, variant: 'warning' }));
    }

    _showError(title, error) {
        const message = error?.body?.message || error?.message || 'Unknown error';
        this.dispatchEvent(new ShowToastEvent({ title, message, variant: 'error' }));
    }
}