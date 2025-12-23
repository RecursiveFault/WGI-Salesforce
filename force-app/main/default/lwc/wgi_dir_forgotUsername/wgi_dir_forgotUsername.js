import findUsername from '@salesforce/apex/WGI_Portal_Utils.findUsername';
import Utils from 'c/utils';

export default class Wgi_dir_forgotUsername extends Utils {

  handleSubmit() {
    let email = this.template.querySelector('lightning-input').value;
    
    if (email) {
      findUsername({email : email})
      .then(() => {
      })
      .catch(error => {
        console.error('ERROR findUsername', error);
      })
      .finally(() => {
        this.navigateToLoginPage();
      });
    }
  }
}