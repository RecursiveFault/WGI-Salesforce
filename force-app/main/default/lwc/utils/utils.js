import { LightningElement } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

class Utils extends NavigationMixin(LightningElement) {
  /****************************** DATE/TIMES *******************************/

  getNameOfMonth(dateObj) {
    var monthNames = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    return monthNames[dateObj.getMonth()];
  }

  getFormattedDate(dateObj) {
    var month = this.getNameOfMonth(dateObj);
    var day = String(dateObj.getDate());
    var year = dateObj.getFullYear();
    return month + "\n" + day + ", " + year;
  }

  getNameOfMonthAbrv(dateObj) {
    var monthNames = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "June",
      "July",
      "Aug",
      "Sept",
      "Oct",
      "Nov",
      "Dec"
    ];
    return monthNames[dateObj.getMonth()];
  }

  getFormattedDateAbrv(dateObj) {
    var month = this.getNameOfMonthAbrv(dateObj);
    var day = String(dateObj.getDate());
    var year = dateObj.getFullYear();
    return month + "\n" + day + ", " + year;
  }

  getTimeOfDay(dateObj) {
    var hours = dateObj.getHours().toString().substring(0, 2);
    if (hours < 12) {
      return "morning";
    } else if (hours < 17) {
      return "afternoon";
    } 
      return "evening";
    
  }

  /****************************** CONTEXT *******************************/

  isExperienceBuilder() {
    return window.location.href.includes("builder") || window.location.href.includes("livepreview");
  }

  /****************************** NAVIGATION *******************************/

  navigateToPageLocation(href) {
    window.open(href);
  }

  navigateToRecordPage(recordId, objectApiName) {
    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",
      attributes: {
        recordId: recordId,
        objectApiName: objectApiName,
        actionName: "view"
      }
    });
  }

  navigateToExternalPage(url) {
    this[NavigationMixin.Navigate]({
      type: "standard__webPage",
      attributes: {
        url: url
      }
    });
  }

  navigateToInternalPage(pageName) {
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        name: pageName
      }
    });
  }

  navigateToInternalPageWithParams(pageName, params) {
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        name: pageName
      },
      state: params
    });
  }

  navigateToLoginPage() {
    this[NavigationMixin.Navigate]({
      type: "comm__loginPage",
      attributes: {
        actionName: "login"
      }
    });
  }

  navigateToLoginPageWithParams(params) {
    this[NavigationMixin.Navigate]({
      type: "comm__loginPage",
      attributes: {
        actionName: "login"
      },
      state: params
    });
  }

  makeURLSafe(param) {
    param = param.replaceAll('!','%21');
    param = param.replaceAll('#','%23');
    param = param.replaceAll('$','%24');
    param = param.replaceAll('&','%26');
    param = param.replaceAll('\'','%27');
    param = param.replaceAll('(','%28');
    param = param.replaceAll(')','%29');
    param = param.replaceAll('*','%2A');
    param = param.replaceAll('+','%2B');
    param = param.replaceAll(',','%2C');
    param = param.replaceAll('/','%2F');
    param = param.replaceAll(':','%3A');
    param = param.replaceAll(';','%3B');
    param = param.replaceAll('=','%3D');
    param = param.replaceAll('?','%3F');
    param = param.replaceAll('@','%40');
    param = param.replaceAll('[','%5B');
    param = param.replaceAll(']','%5D');

    return param;
  }

  /****************************** TOAST *******************************/

  showToast(title, message, variant, mode) {
    const evt = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant,
      mode: mode
    });
    this.dispatchEvent(evt);
  }

  /****************************** COOKIES *******************************/

  createCookie(name, value, hours) {
    // Set Expiration Date
    var expires;
    if (hours && hours > 0) {
      const date = new Date();
      date.setTime(date.getTime() + hours * 60 * 60 * 1000);
      expires = "expires=" + date.toGMTString() + "; ";
    } else {
      expires = "";
    }
    document.cookie = name + "=" + value + "; " + expires + "path=/";
  }

  retrieveCookie(cookieName) {
    let cookieParams = document.cookie.split(";");
    for (let i = 0; i < cookieParams.length; i++) {
      let param = cookieParams[i];
      while (param.charAt(0) === " ") {
        param = param.substring(1);
      }
      if (param.indexOf(cookieName) === 0) {
        let p = param.substring(cookieName.length, param.length);
        return p.replace("=", "");
      }
    }
    return "";
  }

  /****************************** COPY TO CLIPBOARD *******************************/

  copyTextToClipboard(content) {
    // Create an input field with the minimum size and place in a not visible part of the screen
    let tempTextAreaField = document.createElement("textarea");
    tempTextAreaField.style = "position:fixed;top:-5rem;height:1px;width:10px;";

    // Assign the content we want to copy to the clipboard to the temporary text area field
    tempTextAreaField.value = content;

    // Append it to the body of the page
    document.body.appendChild(tempTextAreaField);

    // Select the content of the temporary markup field
    tempTextAreaField.select();

    // Run the copy function to put the content to the clipboard
    document.execCommand("copy");

    // Remove the temporary element from the DOM as it is no longer needed
    tempTextAreaField.remove();
  }

  /****************************** MASKS *******************************/

  phoneMask(tel) {
    const x = tel.replace(/\D+/g, "").match(/(\d{0,3})(\d{0,3})(\d{0,4})/);
    return !x[2] ? x[1] : `(${x[1]}) ${x[2]}` + (x[3] ? `-${x[3]}` : ``);
  }

  zipMask(zip) {
    const x = zip.replace(/\D+/g, "").match(/(\d{0,5})(\d{0,4})/);
    return !x[2] ? x[1] : `${x[1]}-${x[2]}`;
  }

  expDateMask(exp) {
    const x = exp.replace(/\D+/g, "").match(/(\d{0,2})(\d{0,2})/);
    return !x[2] ? x[1] : `${x[1]}/${x[2]}`;
  }

  creditCardMask(ccn) {
    const x = ccn.replace(/\D+/g, "").match(/(\d{0,4})(\d{0,4})(\d{0,4})(\d{0,4})/);
    return !x[2] ? x[1] : `${x[1]} ${x[2]}` + (x[3] ? ` ${x[3]}` + (x[4] ? ` ${x[4]}` : ``) : ``);
  }

  /****************************** FILTER *******************************/

  handleFilter(data) {
    // Reset the filtered results to the original array
    let results = data.results.original;

    // Pass records through the picklist filter.
    if (data.filter.filterValue || data.filter.searchValue) {
      results = results.filter((res) => {
        let filterValue = data.filter.filterValue ? data.filter.filterValue.toLowerCase() : null;
        let searchTerm = data.filter.searchValue ? data.filter.searchValue.toLowerCase() : null;
        let foundFilterMatch = false;
        let foundSearchMatch = false;
        for (let i = 0; i < data.filter.filterFields.length; i++) {
          let fieldValue = res[data.filter.filterFields[i]];
          if (fieldValue) {
            if (filterValue) {
              foundFilterMatch =
                fieldValue && fieldValue.toLowerCase().indexOf(filterValue) !== -1
                  ? true
                  : foundFilterMatch;
            }
            if (searchTerm) {
              foundSearchMatch =
                fieldValue && fieldValue.toLowerCase().indexOf(searchTerm) !== -1
                  ? true
                  : foundSearchMatch;
            }
          }
        }
        return filterValue && searchTerm
          ? foundFilterMatch && foundSearchMatch
          : filterValue
          ? foundFilterMatch
          : foundSearchMatch;
      });
    }

    data.results.filtered = results;

    // Reset Page Counts
    data.stats.currentPage = 1;
    data.stats.totalResults = data.results.filtered.length;
    data.stats.totalPages =
      Math.ceil(data.stats.totalResults / data.stats.resultsPerPage) > 0
        ? Math.ceil(data.stats.totalResults / data.stats.resultsPerPage)
        : 1;

    return data;
  }

  handleSort(data) {
    let sortByField = data.filter.sortByField;
    let sortByOrder = data.filter.sortByOrder;
    let sortedList = data.results.filtered;

    sortedList.sort(this.compareValues(sortByField, sortByOrder));

    data.results.filtered = sortedList;

    return data;
  }

  compareValues(sortByField, sortByOrder = "asc") {
    return function innerSort(prop1, prop2) {
      if (!prop1.hasOwnProperty(sortByField)) {
        return 1;
      }
      if (!prop2.hasOwnProperty(sortByField)) {
        return -1;
      }

      // Sort functions for strings
      const varA =
        typeof prop1[sortByField] === "string"
          ? prop1[sortByField].toLowerCase()
          : prop1[sortByField];
      const varB =
        typeof prop2[sortByField] === "string"
          ? prop2[sortByField].toLowerCase()
          : prop2[sortByField];

      // Sort functions for numbers
      let comparison = 0;
      if (varA > varB) {
        comparison = 1;
      } else if (varA < varB) {
        comparison = -1;
      }

      // Handle ascending/descending
      return sortByOrder === "desc" ? comparison * -1 : comparison;
    };
  }

  handlePagination(data) {
    // Validate Valid Current Page
    if (data.stats.currentPage < 1) {
      data.stats.currentPage = 1;
    }
    if (data.stats.currentPage > data.stats.totalPages) {
      data.stats.currentPage = data.stats.totalPages;
    }

    // Initalize new Display Results Array
    let newRecordsToDisplay = [];

    // Get Records to Display on Page
    let pageStartIndex = (data.stats.currentPage - 1) * data.stats.resultsPerPage;
    let pageEndIndex = data.stats.currentPage * data.stats.resultsPerPage;

    for (let i = pageStartIndex; i < pageEndIndex; i++) {
      if (data.results.filtered.length > i) {
        newRecordsToDisplay.push(data.results.filtered[i]);
      }
    }

    // Assign New Records to Display Results
    data.results.display = undefined;
    data.results.display = [...newRecordsToDisplay];

    // Reset Page Counts
    data.stats.disablePrevious = data.stats.currentPage === 1;
    data.stats.disableNext = data.stats.currentPage === data.stats.totalPages;
    data.buttons = this.handleButtonArray(data);

    return data;
  }

  handleButtonArray(data) {
    let buttons = [];

    if (data.stats.totalPages === 1) {
      buttons.push({
        pageNum: 1,
        iconName: null,
        iconClass: null,
        buttonClass: "square-button-container green-square",
        key: 1
      });
    } else {
      // First Button
      buttons.push({
        pageNum: 1,
        iconName: "utility:jump_to_left",
        iconClass: "white-icon",
        buttonClass: data.stats.disablePrevious
          ? "square-button-container disabled-green-square slds-show_medium"
          : "square-button-container green-square slds-show_medium",
        key: "first"
      });
      // Previous Button
      buttons.push({
        pageNum: data.stats.disablePrevious ? data.stats.currentPage : data.stats.currentPage - 1,
        iconName: "utility:chevronleft",
        iconClass: data.stats.disablePrevious ? "disabled-grey-icon" : "grey-icon",
        buttonClass: data.stats.disablePrevious
          ? "square-button-container disabled-grey-square"
          : "square-button-container grey-square",
        key: "prev"
      });
      // Page Number Buttons
      let buttonArrayLength = data.stats.pageWidth < data.stats.breakPoint ? 5 : 7;
      let currentPageAdjustment = data.stats.pageWidth < data.stats.breakPoint ? 1 : 2;

      for (
        let i = data.stats.currentPage - currentPageAdjustment;
        buttons.length < buttonArrayLength && i <= data.stats.totalPages;
        i++
      ) {
        if (i > 0) {
          buttons.push({
            pageNum: i,
            iconName: null,
            iconClass: null,
            buttonClass:
              i === data.stats.currentPage
                ? "square-button-container green-square"
                : "square-button-container grey-square",
            key: "key" + i
          });
        }
      }
      // Next Button
      buttons.push({
        pageNum: data.stats.disableNext ? data.stats.currentPage : data.stats.currentPage + 1,
        iconName: "utility:chevronright",
        iconClass: data.stats.disableNext ? "disabled-grey-icon" : "grey-icon",
        buttonClass: data.stats.disableNext
          ? "square-button-container disabled-grey-square"
          : "square-button-container grey-square",
        key: "next"
      });
      // Last Button
      buttons.push({
        pageNum: data.stats.totalPages,
        iconName: "utility:jump_to_right",
        iconClass: "white-icon",
        buttonClass: data.stats.disableNext
          ? "square-button-container disabled-green-square slds-show_medium"
          : "square-button-container green-square slds-show_medium",
        key: "last"
      });
    }

    return buttons;
  }

  /****************************** COLUMN SIZES *******************************/

  getLargeColumnSize(numOfColumns) {
    switch (numOfColumns) {
      case "1": //1 Column Full Screen
        return 12; //1 Column Desktop
      case "2": //2 Columns Full Screen
        return 6; //2 Columns Desktop
      case "3": //3 Columns Full Screen
        return 4; //3 Column Desktop
      case "4": //4 Columns Full Screen
        return 3; //4 Column Desktop
      case "6": //6 Columns Full Screen
        return 2; //6 Column Desktop
      default:
        return 12; //1 Column Desktop
    }
  }

  getMediumColumnSize(numOfColumns) {
    switch (numOfColumns) {
      case "1": //1 Column Full Screen
        return 12; //1 Column Tablet
      case "2": //2 Columns Full Screen
        return 6; //2 Columns Tablet
      case "3": //3 Columns Full Screen
        return 6; //2 Column Tablet
      case "4": //4 Columns Full Screen
        return 6; //2 Column Tablet
      case "6": //6 Columns Full Screen
        return 4; //3 Column Tablet
      default:
        return 12; //1 Column Tablet
    }
  }

  /****************************** DEFAULT PICKLISTS *******************************/

  spouseTypes() {
    return [
      { label: "Husband", value: "Husband" },
      { label: "Wife", value: "Wife" },
      { label: "Partner", value: "Partner" }
    ];
  }

  relationshipTypes() {
    return [
      { label: "Family", value: "Family" },
      { label: "Father", value: "Father" },
      { label: "Mother", value: "Mother" },
      { label: "Parent", value: "Parent" },
      { label: "Son", value: "Son" },
      { label: "Daughter", value: "Daughter" },
      { label: "Child", value: "Child" },
      { label: "Brother", value: "Brother" },
      { label: "Sister", value: "Sister" },
      { label: "Sibling", value: "Sibling" },
      { label: "Aunt", value: "Aunt" },
      { label: "Uncle", value: "Uncle" },
      { label: "Husband", value: "Husband" },
      { label: "Wife", value: "Wife" },
      { label: "Partner", value: "Partner" },
      { label: "Cousin", value: "Cousin" },
      { label: "Grandmother", value: "Grandmother" },
      { label: "Grandfather", value: "Grandfather" },
      { label: "Grandparent", value: "Grandparent" },
      { label: "Grandson", value: "Grandson" },
      { label: "Granddaughter", value: "Granddaughter" },
      { label: "Grandchild", value: "Grandchild" }
    ];
  }

  dayOfMonth() {
    return [
      { label: "1", value: "1" },
      { label: "2", value: "2" },
      { label: "3", value: "3" },
      { label: "4", value: "4" },
      { label: "5", value: "5" },
      { label: "6", value: "6" },
      { label: "7", value: "7" },
      { label: "8", value: "8" },
      { label: "9", value: "9" },
      { label: "10", value: "10" },
      { label: "11", value: "11" },
      { label: "12", value: "12" },
      { label: "13", value: "13" },
      { label: "14", value: "14" },
      { label: "15", value: "15" },
      { label: "16", value: "16" },
      { label: "17", value: "17" },
      { label: "18", value: "18" },
      { label: "19", value: "19" },
      { label: "20", value: "20" },
      { label: "21", value: "21" },
      { label: "22", value: "22" },
      { label: "23", value: "23" },
      { label: "24", value: "24" },
      { label: "25", value: "25" },
      { label: "26", value: "26" },
      { label: "27", value: "27" },
      { label: "28", value: "28" },
      { label: "Last Day of Month", value: "Last_Day" }
    ];
  }

  months() {
    return [
      { label: "01 - January", value: "01" },
      { label: "02 - February", value: "02" },
      { label: "03 - March", value: "03" },
      { label: "04 - April", value: "04" },
      { label: "05 - May", value: "05" },
      { label: "06 - June", value: "06" },
      { label: "07 - July", value: "07" },
      { label: "08 - August", value: "08" },
      { label: "09 - September", value: "09" },
      { label: "10 - October", value: "10" },
      { label: "11 - November", value: "11" },
      { label: "12 - December", value: "12" }
    ];
  }

  frequencies() {
    return [
      { label: "Monthly", value: "Monthly" },
      { label: "Quarterly", value: "Quarterly" }
    ];
  }

  recurringDonationPrograms() {
    return [
      { label: "General Donor", value: "General Donor" },
      { label: "Life Advocate", value: "Life Advocate" }
    ];
  }

  previousYears() {
    var years = [];
    let currentYear = new Date().getFullYear();
    for (let i = 0; i < 5; i++) {
      years.push({ label: currentYear - i, value: (currentYear - i).toString() });
    }
    return years;
  }

  years() {
    var years = [];
    let currentYear = new Date().getFullYear();
    for (let i = 0; i < 10; i++) {
      years.push({ label: currentYear + i, value: (currentYear + i).toString() });
    }
    return years;
  }

  timeframe() {
    return [
      { label: "Last 60 Days", value: " >= LAST_N_DAYS:60 ORDER BY CloseDate DESC " },
      { label: "This Quarter", value: " = THIS_QUARTER ORDER BY CloseDate ASC " },
      { label: "Last Quarter", value: " = LAST_QUARTER ORDER BY CloseDate ASC " },
      { label: "This Year", value: " = THIS_YEAR ORDER BY CloseDate ASC " },
      { label: "Last Year", value: " = LAST_YEAR ORDER BY CloseDate ASC " }
    ];
  }

  countries() {
    return [
      { label: "United States", value: "United States" },
      { label: "Afghanistan", value: "Afghanistan" },
      { label: "Aland Islands", value: "Aland Islands" },
      { label: "Albania", value: "Albania" },
      { label: "Algeria", value: "Algeria" },
      { label: "Andorra", value: "Andorra" },
      { label: "Angola", value: "Angola" },
      { label: "Anguilla", value: "Anguilla" },
      { label: "Antarctica", value: "Antarctica" },
      { label: "Antigua and Barbuda", value: "Antigua and Barbuda" },
      { label: "Argentina", value: "Argentina" },
      { label: "Armenia", value: "Armenia" },
      { label: "Aruba", value: "Aruba" },
      { label: "Australia", value: "Australia" },
      { label: "Austria", value: "Austria" },
      { label: "Azerbaijan", value: "Azerbaijan" },
      { label: "Bahamas", value: "Bahamas" },
      { label: "Bahrain", value: "Bahrain" },
      { label: "Bangladesh", value: "Bangladesh" },
      { label: "Barbados", value: "Barbados" },
      { label: "Belarus", value: "Belarus" },
      { label: "Belgium", value: "Belgium" },
      { label: "Belize", value: "Belize" },
      { label: "Benin", value: "Benin" },
      { label: "Bermuda", value: "Bermuda" },
      { label: "Bhutan", value: "Bhutan" },
      { label: "Bolivia, Plurinational State of", value: "Bolivia, Plurinational State of" },
      { label: "Bonaire, Sint Eustatius and Saba", value: "Bonaire, Sint Eustatius and Saba" },
      { label: "Bosnia and Herzegovina", value: "Bosnia and Herzegovina" },
      { label: "Botswana", value: "Botswana" },
      { label: "Bouvet Island", value: "Bouvet Island" },
      { label: "Brazil", value: "Brazil" },
      { label: "British Indian Ocean Territory", value: "British Indian Ocean Territory" },
      { label: "Brunei Darussalam", value: "Brunei Darussalam" },
      { label: "Bulgaria", value: "Bulgaria" },
      { label: "Burkina Faso", value: "Burkina Faso" },
      { label: "Burundi", value: "Burundi" },
      { label: "Cambodia", value: "Cambodia" },
      { label: "Cameroon", value: "Cameroon" },
      { label: "Canada", value: "Canada" },
      { label: "Cape Verde", value: "Cape Verde" },
      { label: "Cayman Islands", value: "Cayman Islands" },
      { label: "Central African Republic", value: "Central African Republic" },
      { label: "Chad", value: "Chad" },
      { label: "Chile", value: "Chile" },
      { label: "China", value: "China" },
      { label: "Christmas Island", value: "Christmas Island" },
      { label: "Cocos (Keeling) Islands", value: "Cocos (Keeling) Islands" },
      { label: "Colombia", value: "Colombia" },
      { label: "Comoros", value: "Comoros" },
      {
        label: "Congo, the Democratic Republic of the",
        value: "Congo, the Democratic Republic of the"
      },
      { label: "Congo", value: "Congo" },
      { label: "Cook Islands", value: "Cook Islands" },
      { label: "Costa Rica", value: "Costa Rica" },
      { label: "Cote d'Ivoire", value: "Cote d'Ivoire" },
      { label: "Croatia", value: "Croatia" },
      { label: "Cuba", value: "Cuba" },
      { label: "Curaçao", value: "Curaçao" },
      { label: "Cyprus", value: "Cyprus" },
      { label: "Czech Republic", value: "Czech Republic" },
      { label: "Denmark", value: "Denmark" },
      { label: "Djibouti", value: "Djibouti" },
      { label: "Dominica", value: "Dominica" },
      { label: "Dominican Republic", value: "Dominican Republic" },
      { label: "Ecuador", value: "Ecuador" },
      { label: "Egypt", value: "Egypt" },
      { label: "El Salvador", value: "El Salvador" },
      { label: "Equatorial Guinea", value: "Equatorial Guinea" },
      { label: "Eritrea", value: "Eritrea" },
      { label: "Estonia", value: "Estonia" },
      { label: "Ethiopia", value: "Ethiopia" },
      { label: "Falkland Islands (Malvinas)", value: "Falkland Islands (Malvinas)" },
      { label: "Faroe Islands", value: "Faroe Islands" },
      { label: "Fiji", value: "Fiji" },
      { label: "Finland", value: "Finland" },
      { label: "France", value: "France" },
      { label: "French Guiana", value: "French Guiana" },
      { label: "French Polynesia", value: "French Polynesia" },
      { label: "French Southern Territories", value: "French Southern Territories" },
      { label: "Gabon", value: "Gabon" },
      { label: "Gambia", value: "Gambia" },
      { label: "Georgia", value: "Georgia" },
      { label: "Germany", value: "Germany" },
      { label: "Ghana", value: "Ghana" },
      { label: "Gibraltar", value: "Gibraltar" },
      { label: "Greece", value: "Greece" },
      { label: "Greenland", value: "Greenland" },
      { label: "Grenada", value: "Grenada" },
      { label: "Guadeloupe", value: "Guadeloupe" },
      { label: "Guatemala", value: "Guatemala" },
      { label: "Guernsey", value: "Guernsey" },
      { label: "Guinea-Bissau", value: "Guinea-Bissau" },
      { label: "Guinea", value: "Guinea" },
      { label: "Guyana", value: "Guyana" },
      { label: "Haiti", value: "Haiti" },
      { label: "Heard Island and McDonald Islands", value: "Heard Island and McDonald Islands" },
      { label: "Holy See (Vatican City State)", value: "Holy See (Vatican City State)" },
      { label: "Honduras", value: "Honduras" },
      { label: "Hungary", value: "Hungary" },
      { label: "Iceland", value: "Iceland" },
      { label: "India", value: "India" },
      { label: "Indonesia", value: "Indonesia" },
      { label: "Iran, Islamic Republic of", value: "Iran, Islamic Republic of" },
      { label: "Iraq", value: "Iraq" },
      { label: "Ireland", value: "Ireland" },
      { label: "Isle of Man", value: "Isle of Man" },
      { label: "Israel", value: "Israel" },
      { label: "Italy", value: "Italy" },
      { label: "Jamaica", value: "Jamaica" },
      { label: "Japan", value: "Japan" },
      { label: "Jersey", value: "Jersey" },
      { label: "Jordan", value: "Jordan" },
      { label: "Kazakhstan", value: "Kazakhstan" },
      { label: "Kenya", value: "Kenya" },
      { label: "Kiribati", value: "Kiribati" },
      {
        label: "Korea, Democratic People's Republic of",
        value: "Korea, Democratic People's Republic of"
      },
      { label: "Korea, Republic of", value: "Korea, Republic of" },
      { label: "Kuwait", value: "Kuwait" },
      { label: "Kyrgyzstan", value: "Kyrgyzstan" },
      { label: "Lao People's Democratic Republic", value: "Lao People's Democratic Republic" },
      { label: "Latvia", value: "Latvia" },
      { label: "Lebanon", value: "Lebanon" },
      { label: "Lesotho", value: "Lesotho" },
      { label: "Liberia", value: "Liberia" },
      { label: "Libya", value: "Libya" },
      { label: "Liechtenstein", value: "Liechtenstein" },
      { label: "Lithuania", value: "Lithuania" },
      { label: "Luxembourg", value: "Luxembourg" },
      { label: "Macao", value: "Macao" },
      {
        label: "Macedonia, the former Yugoslav Republic of",
        value: "Macedonia, the former Yugoslav Republic of"
      },
      { label: "Madagascar", value: "Madagascar" },
      { label: "Malawi", value: "Malawi" },
      { label: "Malaysia", value: "Malaysia" },
      { label: "Maldives", value: "Maldives" },
      { label: "Mali", value: "Mali" },
      { label: "Malta", value: "Malta" },
      { label: "Martinique", value: "Martinique" },
      { label: "Mauritania", value: "Mauritania" },
      { label: "Mauritius", value: "Mauritius" },
      { label: "Mayotte", value: "Mayotte" },
      { label: "Mexico", value: "Mexico" },
      { label: "Moldova, Republic of", value: "Moldova, Republic of" },
      { label: "Monaco", value: "Monaco" },
      { label: "Mongolia", value: "Mongolia" },
      { label: "Montenegro", value: "Montenegro" },
      { label: "Montserrat", value: "Montserrat" },
      { label: "Morocco", value: "Morocco" },
      { label: "Mozambique", value: "Mozambique" },
      { label: "Myanmar", value: "Myanmar" },
      { label: "Namibia", value: "Namibia" },
      { label: "Nauru", value: "Nauru" },
      { label: "Nepal", value: "Nepal" },
      { label: "Netherlands", value: "Netherlands" },
      { label: "New Caledonia", value: "New Caledonia" },
      { label: "New Zealand", value: "New Zealand" },
      { label: "Nicaragua", value: "Nicaragua" },
      { label: "Niger", value: "Niger" },
      { label: "Nigeria", value: "Nigeria" },
      { label: "Niue", value: "Niue" },
      { label: "Norfolk Island", value: "Norfolk Island" },
      { label: "Norway", value: "Norway" },
      { label: "Oman", value: "Oman" },
      { label: "Pakistan", value: "Pakistan" },
      { label: "Palestine", value: "Palestine" },
      { label: "Panama", value: "Panama" },
      { label: "Papua New Guinea", value: "Papua New Guinea" },
      { label: "Paraguay", value: "Paraguay" },
      { label: "Peru", value: "Peru" },
      { label: "Philippines", value: "Philippines" },
      { label: "Pitcairn", value: "Pitcairn" },
      { label: "Poland", value: "Poland" },
      { label: "Portugal", value: "Portugal" },
      { label: "Qatar", value: "Qatar" },
      { label: "Reunion", value: "Reunion" },
      { label: "Romania", value: "Romania" },
      { label: "Russian Federation", value: "Russian Federation" },
      { label: "Rwanda", value: "Rwanda" },
      { label: "Saint Barthélemy", value: "Saint Barthélemy" },
      {
        label: "Saint Helena, Ascension and Tristan da Cunha",
        value: "Saint Helena, Ascension and Tristan da Cunha"
      },
      { label: "Saint Kitts and Nevis", value: "Saint Kitts and Nevis" },
      { label: "Saint Lucia", value: "Saint Lucia" },
      { label: "Saint Martin (French part)", value: "Saint Martin (French part)" },
      { label: "Saint Pierre and Miquelon", value: "Saint Pierre and Miquelon" },
      { label: "Saint Vincent and the Grenadines", value: "Saint Vincent and the Grenadines" },
      { label: "Samoa", value: "Samoa" },
      { label: "San Marino", value: "San Marino" },
      { label: "Sao Tome and Principe", value: "Sao Tome and Principe" },
      { label: "Saudi Arabia", value: "Saudi Arabia" },
      { label: "Senegal", value: "Senegal" },
      { label: "Serbia", value: "Serbia" },
      { label: "Seychelles", value: "Seychelles" },
      { label: "Sierra Leone", value: "Sierra Leone" },
      { label: "Singapore", value: "Singapore" },
      { label: "Sint Maarten (Dutch part)", value: "Sint Maarten (Dutch part)" },
      { label: "Slovakia", value: "Slovakia" },
      { label: "Slovenia", value: "Slovenia" },
      { label: "Solomon Islands", value: "Solomon Islands" },
      { label: "Somalia", value: "Somalia" },
      { label: "South Africa", value: "South Africa" },
      {
        label: "South Georgia and the South Sandwich Islands",
        value: "South Georgia and the South Sandwich Islands"
      },
      { label: "South Sudan", value: "South Sudan" },
      { label: "Spain", value: "Spain" },
      { label: "Sri Lanka", value: "Sri Lanka" },
      { label: "Sudan", value: "Sudan" },
      { label: "Suriname", value: "Suriname" },
      { label: "Svalbard and Jan Mayen", value: "Svalbard and Jan Mayen" },
      { label: "Swaziland", value: "Swaziland" },
      { label: "Sweden", value: "Sweden" },
      { label: "Switzerland", value: "Switzerland" },
      { label: "Syrian Arab Republic", value: "Syrian Arab Republic" },
      { label: "Taiwan", value: "Taiwan" },
      { label: "Tajikistan", value: "Tajikistan" },
      { label: "Tanzania, United Republic of", value: "Tanzania, United Republic of" },
      { label: "Thailand", value: "Thailand" },
      { label: "Timor-Leste", value: "Timor-Leste" },
      { label: "Togo", value: "Togo" },
      { label: "Tokelau", value: "Tokelau" },
      { label: "Tonga", value: "Tonga" },
      { label: "Trinidad and Tobago", value: "Trinidad and Tobago" },
      { label: "Tunisia", value: "Tunisia" },
      { label: "Turkey", value: "Turkey" },
      { label: "Turkmenistan", value: "Turkmenistan" },
      { label: "Turks and Caicos Islands", value: "Turks and Caicos Islands" },
      { label: "Tuvalu", value: "Tuvalu" },
      { label: "Uganda", value: "Uganda" },
      { label: "Ukraine", value: "Ukraine" },
      { label: "United Arab Emirates", value: "United Arab Emirates" },
      { label: "United Kingdom", value: "United Kingdom" },
      { label: "Uruguay", value: "Uruguay" },
      { label: "Uzbekistan", value: "Uzbekistan" },
      { label: "Vanuatu", value: "Vanuatu" },
      { label: "Venezuela, Bolivarian Republic of", value: "Venezuela, Bolivarian Republic of" },
      { label: "Viet Nam", value: "Viet Nam" },
      { label: "Virgin Islands, British", value: "Virgin Islands, British" },
      { label: "Wallis and Futuna", value: "Wallis and Futuna" },
      { label: "Western Sahara", value: "Western Sahara" },
      { label: "Yemen", value: "Yemen" },
      { label: "Zambia", value: "Zambia" },
      { label: "Zimbabwe", value: "Zimbabw" }
    ];
  }

  provinces() {
    return [
      { label: "Alberta", value: "Alberta" },
      { label: "British Columbia", value: "British Columbia" },
      { label: "Manitoba", value: "Manitoba" },
      { label: "New Brunswick", value: "New Brunswick" },
      { label: "Newfoundland and Labrador", value: "Newfoundland and Labrador" },
      { label: "Northwest Territories", value: "Northwest Territories" },
      { label: "Nova Scotia", value: "Nova Scotia" },
      { label: "Nunavut", value: "Nunavut" },
      { label: "Ontario", value: "Ontario" },
      { label: "Prince Edward Island", value: "Prince Edward Island" },
      { label: "Quebec", value: "Quebec" },
      { label: "Saskatchewan", value: "Saskatchewan" },
      { label: "Yukon Territories", value: "Yukon Territories" }
    ];
  }

  states() {
    return [
      { label: "Alabama", value: "AL" },
      { label: "Alaska", value: "AK" },
      { label: "Arizona", value: "AZ" },
      { label: "Arkansas", value: "AR" },
      { label: "California", value: "CA" },
      { label: "Colorado", value: "CO" },
      { label: "Connecticut", value: "CT" },
      { label: "Delaware", value: "DE" },
      { label: "District of Columbia", value: "DC" },
      { label: "Florida", value: "FL" },
      { label: "Georgia", value: "GA" },
      { label: "Hawaii", value: "HI" },
      { label: "Idaho", value: "ID" },
      { label: "Illinois", value: "IL" },
      { label: "Indiana", value: "IN" },
      { label: "Iowa", value: "IA" },
      { label: "Kansas", value: "KS" },
      { label: "Kentucky", value: "KY" },
      { label: "Louisiana", value: "LA" },
      { label: "Maine", value: "ME" },
      { label: "Maryland", value: "MD" },
      { label: "Massachusetts", value: "MA" },
      { label: "Michigan", value: "MI" },
      { label: "Minnesota", value: "MN" },
      { label: "Mississippi", value: "MS" },
      { label: "Missouri", value: "MO" },
      { label: "Montana", value: "MT" },
      { label: "Nebraska", value: "NE" },
      { label: "Nevada", value: "NV" },
      { label: "New Hampshire", value: "NH" },
      { label: "New Jersey", value: "NJ" },
      { label: "New Mexico", value: "NM" },
      { label: "New York", value: "NY" },
      { label: "North Carolina", value: "NC" },
      { label: "North Dakota", value: "ND" },
      { label: "Ohio", value: "OH" },
      { label: "Oklahoma", value: "OK" },
      { label: "Oregon", value: "OR" },
      { label: "Pennsylvania", value: "PA" },
      { label: "Rhode Island", value: "RI" },
      { label: "South Carolina", value: "SC" },
      { label: "South Dakota", value: "SD" },
      { label: "Tennessee", value: "TN" },
      { label: "Texas", value: "TX" },
      { label: "Utah", value: "UT" },
      { label: "Vermont", value: "VT" },
      { label: "Virginia", value: "VA" },
      { label: "Washington", value: "WA" },
      { label: "West Virginia", value: "WV" },
      { label: "Wisconsin", value: "WI" },
      { label: "Wyoming", value: "WY" }
    ];
  }

  statesInverse() {
    return [
      { label: "AL", value: "Alabama" },
      { label: "AK", value: "Alaska" },
      { label: "AZ", value: "Arizona" },
      { label: "AR", value: "Arkansas" },
      { label: "CA", value: "California" },
      { label: "CO", value: "Colorado" },
      { label: "CT", value: "Connecticut" },
      { label: "DE", value: "Delaware" },
      { label: "DC", value: "District of Columbia" },
      { label: "FL", value: "Florida" },
      { label: "GA", value: "Georgia" },
      { label: "HI", value: "Hawaii" },
      { label: "ID", value: "Idaho" },
      { label: "IL", value: "Illinois" },
      { label: "IN", value: "Indiana" },
      { label: "IA", value: "Iowa" },
      { label: "KS", value: "Kansas" },
      { label: "KY", value: "Kentucky" },
      { label: "LA", value: "Louisiana" },
      { label: "ME", value: "Maine" },
      { label: "MD", value: "Maryland" },
      { label: "MA", value: "Massachusetts" },
      { label: "MI", value: "Michigan" },
      { label: "MN", value: "Minnesota" },
      { label: "MS", value: "Mississippi" },
      { label: "MO", value: "Missouri" },
      { label: "MT", value: "Montana" },
      { label: "NE", value: "Nebraska" },
      { label: "NV", value: "Nevada" },
      { label: "NH", value: "New Hampshire" },
      { label: "NJ", value: "New Jersey" },
      { label: "NM", value: "New Mexico" },
      { label: "NY", value: "New York" },
      { label: "NC", value: "North Carolina" },
      { label: "ND", value: "North Dakota" },
      { label: "OH", value: "Ohio" },
      { label: "OK", value: "Oklahoma" },
      { label: "OR", value: "Oregon" },
      { label: "PA", value: "Pennsylvania" },
      { label: "RI", value: "Rhode Island" },
      { label: "SC", value: "South Carolina" },
      { label: "SD", value: "South Dakota" },
      { label: "TN", value: "Tennessee" },
      { label: "TX", value: "Texas" },
      { label: "UT", value: "Utah" },
      { label: "VT", value: "Vermont" },
      { label: "VA", value: "Virginia" },
      { label: "WA", value: "Washington" },
      { label: "WV", value: "West Virginia" },
      { label: "WI", value: "Wisconsin" },
      { label: "WY", value: "Wyoming" }
    ];
  }

  contactType() {
    return [
      {label: 'Primary Contact', value: 'Primary Contact'},
      {label: 'Secondary Contact', value: 'Secondary Contact'},
      {label: 'Financial Contact', value: 'Financial Contact'}
    ];
  }
  divisionType() {
    return [
      {label: 'Color Guard', value: 'Color Guard'},
      {label: 'Percussion', value: 'Percussion'},
      {label: 'Winds', value: 'Winds'}
    ];
  }
  colorguardClass() {
    return [
      {label: 'Independent Regional A', value: 'Independent Regional A'},
      {label: 'Independent A', value: 'Independent A'},
      {label: 'Independent Open', value: 'Independent Open'},
      {label: 'Independent World', value: 'Independent World'},
      {label: 'Scholastic Regional A', value: 'Scholastic Regional A'},
      {label: 'Scholastic A', value: 'Scholastic A'},
      {label: 'Scholastic Open', value: 'Scholastic Open'},
      {label: 'Scholastic World', value: 'Scholastic World'},
      {label: 'Junior', value: 'Junior'},
    ];
  }
  percussionClass() {
    return [
      {label: 'Independent Marching A', value: 'Independent Marching A'},
      {label: 'Independent Marching Open', value: 'Independent Marching Open'},
      {label: 'Independent Marching World', value: 'Independent Marching World'},
      {label: 'Scholastic Marching A', value: 'Scholastic Marching A'},
      {label: 'Scholastic Marching Open', value: 'Scholastic Marching Open'},
      {label: 'Scholastic Marching World', value: 'Scholastic Marching World'},
      {label: 'Scholastic Concert A', value: 'Scholastic Concert A'},
      {label: 'Scholastic Concert Open', value: 'Scholastic Concert Open'},
      {label: 'Scholastic Concert World', value: 'Scholastic Concert World'},
    ];
  }
  windsClass() {
    return [
      {label: 'Independent A Winds', value: 'Independent A Winds'},
      {label: 'Independent Open Winds', value: 'Independent Open Winds'},
      {label: 'Independent World Winds', value: 'Independent World Winds'},
      {label: 'Scholastic A Winds', value: 'Scholastic A Winds'},
      {label: 'Scholastic Open Winds', value: 'Scholastic Open Winds'},
      {label: 'Scholastic World Winds', value: 'Scholastic World Winds'}
    ];
  }
  yesOrNo() {
    return [
      {label: 'Yes', value: 'true'},
      {label: 'No', value: 'false'}
    ];
  }
}

export default Utils;