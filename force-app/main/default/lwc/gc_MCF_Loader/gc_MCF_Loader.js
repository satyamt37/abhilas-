import { LightningElement } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import MCF_Loader from '@salesforce/resourceUrl/MCF_Loader';

export default class Gc_MCF_Loader extends LightningElement {
	isRendered = false;
	compKey = "9A1E96AD6EFE4D6687677237E231333A";
	comp;
	lib;
	
	anim_container;
	canvas;
	dom_overlay_container; 

	renderedCallback(){
		if(!this.isRendered){
			this.isRendered = true;
			if(window.createjs && window.AdobeAn){
				try {
					this.comp=window.AdobeAn.getComposition(this.compKey);
    				this.lib=this.comp.getLibrary();
				} catch(e){
					// lib not loaded
				}
			}
			if(this.comp && this.lib){
				this.initialize();
			} else {
				loadScript(this, MCF_Loader + '/createjs.js') // this script needs to load first, which is why we don't use Promise.all
				.then(() =>{
					loadScript(this, MCF_Loader + '/MCF_loader.js')
					.then(() =>{
						this.comp=window.AdobeAn.getComposition(this.compKey);
						this.lib=this.comp.getLibrary();
						this.initialize({},this.comp);
					})
					.catch(error => {
						console.log('Failed to load MCF_Loader : ' + error);
					});
				})
				.catch(error => {
					console.log('Failed to load MCF_Loader : ' + error);
				});
			}
		}
	}

	disconnectedCallback(){
		if(window.createjs){
			window.createjs.Ticker.removeEventListener("tick", window.stage);
		}
		window.stage = undefined;
		window.exportRoot = undefined;
		window.fnStartAnimation = undefined;
	}

	initialize(){
		this.anim_container = this.template.querySelector('.animation_container');
		this.canvas = this.template.querySelector('.canvas');
		this.dom_overlay_container = this.template.querySelector('.dom_overlay_container')
		var ss = this.comp.getSpriteSheet();
		window.exportRoot = new this.lib.MCF_loader();
		window.stage = new this.lib.Stage(this.canvas);
		//Registers the "tick" event listener.    
		const instance = this;
		window.fnStartAnimation = function() {
			window.stage.addChild(window.exportRoot);
			window.createjs.Ticker.framerate = instance.lib.properties.fps;
			window.createjs.Ticker.addEventListener("tick", window.stage);
		}
		//Code to support hidpi screens and responsive scaling.    
		window.AdobeAn.makeResponsive(false,'both',false,1,[this.canvas,this.anim_container,this.dom_overlay_container]);
		window.AdobeAn.compositionLoaded(this.lib.properties.id);
		window.fnStartAnimation();
	}
}