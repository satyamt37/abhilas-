import { LightningElement, api } from 'lwc';
import { booleanValue } from 'c/gc_CVA_Utilities';

const THUMBS = ['start', 'end'];

export default class Gc_CVA_GenericSlider extends LightningElement {
	
	// default values for api-based variables
    _max = 0;
    _min = 0;
    _step = 1;
    _start; // getter will set to _min if null
    _end; // getter will set to _max if null
	_sliderLabel = '';
	_rangeUnits = '';
	_showLabel = false;
	_showRangeLabel = false;
	_showTicks = false;
	_showScale = false;
	_endCapsOnly = false;
	_isDisabled = false;
	_scaleLabel = "";

	@api ticks = []; // {label: tickLabel, value: tickValue} // value must be numeric

	// values set by init and sliding action
    _startValueInPixels;
    _endValueInPixels;
    currentThumb;
    currentThumbName; 
    currentThumbPositionX;  
    maxRange = 0;
	offsetMax = 0;

    isMoving = false;
    rendered = false;
    showSlider = true;

	// elements of the slider and related properties
	wrapper;
    slider;
	sliderWidth;
    sliderRange;

	/* api reset method */
	@api 
	reset(){
		this._start = this.min;
		this._end = this.max;
		this.setStartAndEnd(true);
	}


	/* api getters and setters */

    @api
    get min() {
        return this._min;
    }
    set min(value) {
        this._min = parseFloat(value);
    }
    @api
    get max() {
        return this._max;
    }
    set max(value) {
        this._max = parseFloat(value);
    }

    @api
    get step() {
        return this._step;
    }
    set step(value) {
        this._step = parseFloat(value);
    }

    @api
    get start() {
		if(!this._start && this._start!==0){
			return this.min;
		}
        return this._start;
    };
    set start(value) {
        this._start = this.setBoundries(value);
    }

    @api
    get end() {
		if(!this._end && this._end!==0){
			return this.max;
		}
        return this._end;
    };
    set end(value) {
        this._end = this.setBoundries(value);
    }

	@api 
	get sliderLabel(){
		return this._sliderLabel;
	}
	set sliderLabel(value){
		this._sliderLabel = value;
	}

	@api 
	get showLabel(){
		return this._showLabel;
	}
	set showLabel(value){
		this._showLabel = booleanValue(value) && this._sliderLabel;
	}

	@api 
	get rangeUnits(){
		return this._rangeUnits;
	}
	set rangeUnits(value){
		this._rangeUnits = value;
	}

	@api 
	get showRangeLabel(){
		return this._showRangeLabel;
	}
	set showRangeLabel(value){
		this._showRangeLabel = booleanValue(value);
	}

	@api 
	get showTicks(){
		return this._showTicks;
	}
	set showTicks(value){
		this._showTicks = booleanValue(value);
	}

	@api
	get showScale(){
		return this._showScale;
	}
	set showScale(value){
		this._showScale = booleanValue(value);
	}
	
	@api
	get endCapsOnly(){
		return this._endCapsOnly;
	}
	set endCapsOnly(value){
		this._endCapsOnly = booleanValue(value);
	}

	@api
	get scaleLabel(){
		return this._scaleLabel;
	}
	set scaleLabel(value){
		this._scaleLabel = value;
	}

	@api
	get isDisabled(){
		return this._isDisabled;
	}
	set isDisabled(value){
		this._isDisabled = booleanValue(value);
	}

	/* additional getters */

	get showLabels(){
		return this.showLabel || this.showRangeLabel;
	}

	get activeSliderRange(){
		let returnValue;
		if(this.showRangeLabel){
			returnValue = this._start + " - " + this._end + this.rangeUnits;
		}
		return returnValue;
	}

	get tickList(){
		let ticks = [];
		if(this.rendered){
			ticks = [... this.ticks];
			if(!ticks || !ticks.length){
				ticks = [];
				ticks.push({
					label: (this.min + " " + this.scaleLabel).trim(),
					value: this.min
				});
				for(let i=this.min + this.step; i<this.max; i+=this.step){
					ticks.push({
						label: (i + " " + this.scaleLabel).trim(),
						value: i
					});
				}
				ticks.push({
					label: (this.max + " " + this.scaleLabel).trim(),
					value: this.max
				});
			}
			let hasMin = false;
			let hasMax = false;
			ticks.forEach((tick)=>{
				let value = parseFloat(tick.value);
				if(value===this.min){
					hasMin = true;
					tick.className = "min";
					tick.style = "";
					tick.labelStyle = "";
				} else if(value===this.max){
					hasMax = true;
					tick.className = "max";
					tick.style = "";
					tick.labelStyle = "";
				} else {
					let styleBase = this.convertValueToPixels(tick.value) + "px"
					tick.className = "";
					tick.style = "left:" + styleBase + ";";
					tick.labelStyle = "left:calc(" + styleBase + " - var(--scale-width)/2 + var(--tick-width)/2);"
				}
			});
			if(!hasMin){
				ticks.unshift({
					label: (this.min + " " + this.scaleLabel).trim(),
					value: this.min,
					className: "min",
					style: "",
					labelStyle: ""
				});
			}
			if(!hasMax){
				ticks.push({
					label: (this.max + " " + this.scaleLabel).trim(),
					value: this.max,
					className: "max",
					style: "",
					labelStyle: ""
				});
			}
		}
		return ticks;
	}

	get scaleList(){
		let scale = [... this.tickList];
		if(this.endCapsOnly){
			scale = [];
			this.tickList.forEach((tick)=>{
				if(tick.value===this.min || tick.value===this.max){
					scale.push(tick);
				}
			})
		}
		return scale;
	}

	connectedCallback(){
		window.addEventListener("resize", this._handler = this.handleResize.bind(this));
	}

	renderedCallback(){
		if(!this.rendered){
			this.initSlider();
		}
	}

	handleResize(){
		this.wrapper = this.template.querySelector('.genericSlider');
		this.sliderWidth = this.wrapper.offsetWidth;
		this.slider = this.template.querySelector('.slider');
		this.slider.style.setProperty('--slider-width', `${this.sliderWidth}px`);
		this.sliderRange = this.template.querySelector('.range');
		const thumb = this.template.querySelector('.thumb');
		if (this.slider && thumb) {
			this.maxRange = this.slider.offsetWidth - thumb.offsetWidth;
			this.offsetMax = this.max - this.min;
			this.setStartAndEnd(true);
		}
	}

    initSlider() {
		this.rendered = true;
		this.handleResize();
    }

    setBoundries(value) {
        let _value = typeof value === 'number' ? value : parseFloat(value);
        _value = _value < 0 ? 0 : value; 
        return _value > this.max ? this.max : _value < this.min ? this.min : _value; 
    }

    convertValueToPixels(value) {
        return parseFloat(((value-this.min) / this.offsetMax) * this.maxRange).toFixed(2);
    }

    convertPixelsToValue(value, step = 1) {
        let _value = parseFloat((value / this.maxRange) * this.offsetMax) + this.min;
        _value = this.adjustForStep(_value, step);
        return parseFloat(_value.toFixed(2));
    }

	adjustForStep(value, step = 1) {
		let _value = parseFloat(value);
		_value = step > 0 ? Math.round(_value / step) * step : _value;
		return _value;
	}

    handleMouseDown(event) {
        const thumbId = event.target.dataset.name;
        if (THUMBS.includes(thumbId) && !this.isDisabled) {
            this.currentThumbName = thumbId;
            this.currentThumb = event.target;
            const startX = event.clientX || event.touches[0].clientX;
            this.currentThumbPositionX = startX - this.currentThumb.getBoundingClientRect().left;
            this.isMoving = true;
        }
    }

    onMouseMove(event) {
		event.preventDefault();
		event.stopPropagation();
        if(this.isMoving && !this.isDisabled) {
            const currentX = event.clientX || event.targetTouches[0].clientX;
            let moveX = currentX - this.currentThumbPositionX - this.slider.getBoundingClientRect().left;

            let moveValue = this.convertPixelsToValue(moveX, 1); 
			// allows smooth movement of the slider when step is higher than 1
            moveValue = this.setBoundries(moveValue);
            // moveX = this.convertValueToPixels(moveValue);

			let currentThumbName = (moveValue > this._end) ? 'end' : (moveValue < this._start) ? 'start' : this.currentThumbName;
            switch (currentThumbName) {
                case 'start':
                    this._startValueInPixels = moveX;
                    this._start = moveValue;
                    break;
                case 'end':
                    this._endValueInPixels = moveX;
                    this._end = moveValue;
                    break;
            }
			this.setStartAndEnd(false);
        } else {
            event.preventDefault();
        }
    }

    onMouseUp(event) {
		event.preventDefault();
		if(this.isMoving && !this.isDisabled){
			this.setStartAndEnd(true);
			this.onChangeValue();
			this.isMoving = false;
			this.currentThumb = null;
			this.currentThumbName = null;
			this.currentThumbPositionX = null;
		}
    }

	onTickClick(event) {
		if(!this.isMoving && !this.isDisabled){
			const tickValue = parseFloat(event.target.dataset.value);
			//console.log(tickValue);
			if(this._start > tickValue){ // move our start back
				this._startValueInPixels = this.convertValueToPixels(tickValue);
				this._start = tickValue;
				this.setStartAndEnd(true);
			} else if(this._end < tickValue){ // move our end forward
				this._endValueInPixels = this.convertValueToPixels(tickValue);
				this._end = tickValue;
				this.setStartAndEnd(true);
			}
			// otherwise our value is somewhere in-between, 
			// so we don't know which pointer to move
		}
	}

    setThumb(thumbName, valueInPixels) {
        const thumbs = this.slider.querySelectorAll('.thumb');
		thumbs.forEach(thumb => {
            if (thumb.dataset.name === thumbName) {
                thumb.style.setProperty('--thumb-left-position', `${valueInPixels}px`);
            }
        });
    }

    setRange(start, end) {
        const maxThumb = Math.max(start, end);
        const minThumb = Math.min(start, end);
        const width = Math.abs(maxThumb - minThumb);
        this.sliderRange.style.setProperty('--range-left-position', `${minThumb}px`);
        this.sliderRange.style.setProperty('--range-width', `${width}px`);
    }

    onChangeValue() { 
		// send the parent component a custom 'change' event
        this.dispatchEvent(new CustomEvent('change', {
            detail: {
                start: this.start,
                end: this.end
            }
        }));
    }

	clearMove(event){
		event.stopPropagation();
		this.isMoving = false;
	}

	setStartAndEnd(adjustForStep){
		let start = this.start;
		let end = this.end;
		let startValueInPixels = this._startValueInPixels;
		let endValueInPixels = this._endValueInPixels;
		if(adjustForStep){
			start = this.adjustForStep(start, this.step);
			end = this.adjustForStep(end, this.step);
			startValueInPixels = this.convertValueToPixels(start);
			endValueInPixels = this.convertValueToPixels(end);
		}
		if(start > end){
			this._end = start;
			this._endValueInPixels = startValueInPixels;
			this._start = end;
			this._startValueInPixels = endValueInPixels;
		} else {
			this._end = end;
			this._endValueInPixels = endValueInPixels;
			this._start = start;
			this._startValueInPixels = startValueInPixels;
		}
		this.setThumb('start', this._startValueInPixels);
		this.setThumb('end', this._endValueInPixels);
		this.setRange(this._startValueInPixels, this._endValueInPixels);
	}
}