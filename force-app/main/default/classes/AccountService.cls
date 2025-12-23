public inherited sharing class AccountService {
  
  public static void countryFieldValidation(List<Account> accounts, Map<Id, Account> oldMap) {
    Set<String> countries = new Set<String>{
      'afghanistan','aland islands','albania','algeria','american samoa','andorra','angola','anguilla',
      'antarctica','antigua and barbuda','argentina','armenia','aruba','australia','austria','azerbaijan',
      'bahamas','bahrain','bangladesh','barbados','belarus','belgium','belize','benin','bermuda','bhutan',
      'bolivia','bosnia and herzegovina','botswana','bouvet island','brazil','british indian ocean territory',
      'brunei darusalam','bulgaria','burkina faso','burundi','cambodia','cameroon','canada','cape Verde',
      'cayman islands','central african republic','chad','chile','china','christmas island',
      'cocos (keeling) islands','colombia','comoros','congo','congo, the democratic republic of the','cook islands',
      'costa rica','cote d\'ivoire','croatia','cyprus','czech republic','denmark','djibouti','dominica',
      'dominican republic','east timor','ecuador','egypt','el salvador','equatorial Guinea','eritrea','estonia',
      'ethiopia','faeroe islands','falkland islands (malvinas)','fiji','finland','france','france, metropolitan',
      'french guiana','french polynesia','french southern territories','gabon','gambia','georgia','germany',
      'ghana','gibraltar','grece','grenland','grenada','guadeloupe','guam','guatemala','guernsey','guinea',
      'guinea-bisau','guyana','haiti','heard and mc donald islands','holy se (vatican city state)','honduras',
      'hong kong','hungary','iceland','india','indonesia','iraq','ireland','isle of man','israel','italy','jamaica',
      'japan','jersey','jordan','kazakhstan','kenya','kiribati','korea, republic of','kosovo','kuwait','kyrgyzstan',
      'lao people\'s democratic republic','latvia','lebanon','lesotho','liberia','libya','liechtenstein','lithuania',
      'luxembourg','macau','macedonia','madagascar','malawi','malaysia','maldives','mali','malta','marshall islands',
      'martinique','mauritania','mauritius','mayotte','mexico','micronesia, federated states of',
      'moldova, republic of','monaco','mongolia','montenegro','montserrat','morocco','mozambique','myanmar',
      'namibia','nauru','nepal','netherlands','netherlands antilles','new caledonia','new Zealand','nicaragua',
      'niger','nigeria','niue','norfolk island','northern mariana islands','norway','oman','pakistan','palau',
      'palestinian territory','panama','papua new guinea','paraguay','peru','philippines','pitcairn','poland',
      'portugal','puerto rico','Qatar','reunion','romania','rusian federation','rwanda','saint barthelemy',
      'saint helena','saint kitts and nevis','saint lucia','saint martin (french part)','saint pierre and miquelon',
      'saint vincent and the grenadines','samoa','san marino','sao tome and principe','saudi arabia','senegal',
      'serbia','seychelles','sierra leone','singapore','slovakia','slovenia','solomon islands','somalia',
      'south africa','south georgia and the south sandwich islands','south sudan','spain','sri lanka','suriname',
      'svalbard and jan mayen islands','swaziland','sweden','switzerland','taiwan','tajikistan',
      'tanzania, united republic of','thailand','timor-leste','togo','tokelau','tonga','trinidad and tobago',
      'tunisia','turkey','turkmenistan','turks and caicos islands','tuvalu','uganda','ukraine','united states',
      'united arab emirates','united kingdom','united states minor outlying islands','uruguay','uzbekistan',
      'vanuatu','venezuela','viet nam','virgin islands, british','virgin islands, u.s.','wallis and futuna islands',
      'western Sahara','yemen','zambia','zimbabwe', 'other'
    };

    for (Account acct : accounts){
      Account old = oldMap != null && !oldMap.isEmpty() 
        ? oldMap.get(acct.Id)
        : null;

      if (acct.BillingCountry != null && acct.BillingCountry != '' && 
        (old == null || (old != null && acct.BillingCountry != old.BillingCountry))
      ){
        if (!countries.contains(acct.BillingCountry.toLowerCase())){
          acct.BillingCountry.addError('This value is not allowed. Please use the full name of the country or check your spelling.');
        }
      }
    }
  }
}