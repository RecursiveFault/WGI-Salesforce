import { LightningElement, api } from 'lwc';

export default class Wgi_dir_header extends LightningElement {
  @api title;
  @api subtitle;
  @api align;

  connectedCallback() {}

  renderedCallback() {
    let i = 0;
    this.template.querySelectorAll(".heading-container").forEach(container => {
      if (container) {      
        let style = i == 0 ? "font-size: 48px;" : "font-size: 24px; font-weight: normal; text-transform: none;";
        switch (this.align) {
          case "Left":
            container.style = "text-align: left !important; " + style;
            break;
          case "Right":
            container.style = "text-align: right !important; " + style;
            break;
          case "Center":
            container.style = "text-align: center !important; " + style;
            break;
          default:
            break;
        }
        i++;
      }
    });
  }
}