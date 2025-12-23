@IsTest
public with sharing class WordpressCountriesTest {
  @IsTest
  static void testGetCountryName() {
    String countryCode1 = 'ZZ';
    String countryCode2 = 'ZW';
    String countryCode3 = 'ZM';
    String countryCode4 = 'YE';
    String countryCode5 = 'EH';
    String countryCode6 = 'WF';
    String countryCode7 = 'VI';
    String countryCode8 = 'VG';
    String countryCode9 = 'VN';
    String countryCode10 = 'VE';
    String countryCode11 = 'VU';
    String countryCode12 = 'UZ';
    String countryCode13 = 'UY';
    String countryCode14 = 'UM';
    String countryCode15 = 'GB';
    String countryCode16 = 'AE';
    String countryCode17 = 'UA';
    String countryCode18 = 'UG';
    String countryCode19 = 'TV';
    String countryCode20 = 'TC';
    String countryCode21 = 'TM';
    String countryCode22 = 'TR';
    String countryCode23 = 'TN';
    String countryCode24 = 'TT';
    String countryCode25 = 'TO';
    String countryCode26 = 'TK';
    String countryCode27 = 'TG';
    String countryCode28 = 'TL';
    String countryCode29 = 'TH';
    String countryCode30 = 'TZ';
    String countryCode31 = 'TJ';
    String countryCode32 = 'TW';
    String countryCode33 = 'CH';
    String countryCode34 = 'SE';
    String countryCode35 = 'SZ';
    String countryCode36 = 'SJ';
    String countryCode37 = 'SR';
    String countryCode38 = 'LK';
    String countryCode39 = 'ES';
    String countryCode40 = 'SS';
    String countryCode41 = 'GS';
    String countryCode42 = 'ZA';
    String countryCode43 = 'SO';
    String countryCode44 = 'SB';
    String countryCode45 = 'SI';
    String countryCode46 = 'SK';
    String countryCode47 = 'SG';
    String countryCode48 = 'SL';

    Test.startTest();

    String countryName1 = new WordpressCountries().getCountryName(countryCode1);
    String countryName2 = new WordpressCountries().getCountryName(countryCode2);
    String countryName3 = new WordpressCountries().getCountryName(countryCode3);
    String countryName4 = new WordpressCountries().getCountryName(countryCode4);
    String countryName5 = new WordpressCountries().getCountryName(countryCode5);
    String countryName6 = new WordpressCountries().getCountryName(countryCode6);
    String countryName7 = new WordpressCountries().getCountryName(countryCode7);
    String countryName8 = new WordpressCountries().getCountryName(countryCode8);
    String countryName9 = new WordpressCountries().getCountryName(countryCode9);
    String countryName10 = new WordpressCountries().getCountryName(countryCode10);
    String countryName11 = new WordpressCountries().getCountryName(countryCode11);
    String countryName12 = new WordpressCountries().getCountryName(countryCode12);
    String countryName13 = new WordpressCountries().getCountryName(countryCode13);
    String countryName14 = new WordpressCountries().getCountryName(countryCode14);
    String countryName15 = new WordpressCountries().getCountryName(countryCode15);
    String countryName16 = new WordpressCountries().getCountryName(countryCode16);
    String countryName17 = new WordpressCountries().getCountryName(countryCode17);
    String countryName18 = new WordpressCountries().getCountryName(countryCode18);
    String countryName19 = new WordpressCountries().getCountryName(countryCode19);
    String countryName20 = new WordpressCountries().getCountryName(countryCode20);
    String countryName21 = new WordpressCountries().getCountryName(countryCode21);
    String countryName22 = new WordpressCountries().getCountryName(countryCode22);
    String countryName23 = new WordpressCountries().getCountryName(countryCode23);
    String countryName24 = new WordpressCountries().getCountryName(countryCode24);
    String countryName25 = new WordpressCountries().getCountryName(countryCode25);
    String countryName26 = new WordpressCountries().getCountryName(countryCode26);
    String countryName27 = new WordpressCountries().getCountryName(countryCode27);
    String countryName28 = new WordpressCountries().getCountryName(countryCode28);
    String countryName29 = new WordpressCountries().getCountryName(countryCode29);
    String countryName30 = new WordpressCountries().getCountryName(countryCode30);
    String countryName31 = new WordpressCountries().getCountryName(countryCode31);
    String countryName32 = new WordpressCountries().getCountryName(countryCode32);
    String countryName33 = new WordpressCountries().getCountryName(countryCode33);
    String countryName34 = new WordpressCountries().getCountryName(countryCode34);
    String countryName35 = new WordpressCountries().getCountryName(countryCode35);
    String countryName36 = new WordpressCountries().getCountryName(countryCode36);
    String countryName37 = new WordpressCountries().getCountryName(countryCode37);
    String countryName38 = new WordpressCountries().getCountryName(countryCode38);
    String countryName39 = new WordpressCountries().getCountryName(countryCode39);
    String countryName40 = new WordpressCountries().getCountryName(countryCode40);
    String countryName41 = new WordpressCountries().getCountryName(countryCode41);
    String countryName42 = new WordpressCountries().getCountryName(countryCode42);
    String countryName43 = new WordpressCountries().getCountryName(countryCode43);
    String countryName44 = new WordpressCountries().getCountryName(countryCode44);
    String countryName45 = new WordpressCountries().getCountryName(countryCode45);
    String countryName46 = new WordpressCountries().getCountryName(countryCode46);
    String countryName47 = new WordpressCountries().getCountryName(countryCode47);
    String countryName48 = new WordpressCountries().getCountryName(countryCode48);

    System.assertEquals('Other', countryName1);

    Test.stopTest();
  }

  @IsTest
  static void testGetCountryCode() {
    String countryName1 = 'Other';
    Set<String> countries = new Set<String>{
      'afghanistan',
      'aland islands',
      'albania',
      'algeria',
      'american samoa',
      'andorra',
      'angola',
      'anguilla',
      'antarctica',
      'antigua and barbuda',
      'argentina',
      'armenia',
      'aruba',
      'australia',
      'austria',
      'azerbaijan',
      'bahamas',
      'bahrain',
      'bangladesh',
      'barbados',
      'belarus',
      'belgium',
      'belize',
      'benin',
      'bermuda',
      'bhutan',
      'bolivia',
      'bosnia and herzegovina',
      'botswana',
      'bouvet island',
      'brazil',
      'british indian ocean territory',
      'brunei darusalam',
      'bulgaria',
      'burkina faso',
      'burundi',
      'cambodia',
      'cameroon',
      'canada',
      'cape Verde',
      'cayman islands',
      'central african republic',
      'chad',
      'chile',
      'china',
      'christmas island',
      'cocos (keeling) islands',
      'colombia',
      'comoros',
      'congo',
      'congo, the democratic republic of the',
      'cook islands',
      'costa rica',
      'cote d\'ivoire',
      'croatia',
      'cyprus',
      'czech republic',
      'denmark',
      'djibouti',
      'dominica',
      'dominican republic',
      'east timor',
      'ecuador',
      'egypt',
      'el salvador',
      'equatorial Guinea',
      'eritrea',
      'estonia',
      'ethiopia',
      'faeroe islands',
      'falkland islands (malvinas)',
      'fiji',
      'finland',
      'france',
      'france, metropolitan',
      'french guiana',
      'french polynesia',
      'french southern territories',
      'gabon',
      'gambia',
      'georgia',
      'germany',
      'ghana',
      'gibraltar',
      'grece',
      'grenland',
      'grenada',
      'guadeloupe',
      'guam',
      'guatemala',
      'guernsey',
      'guinea',
      'guinea-bisau',
      'guyana',
      'haiti',
      'heard and mc donald islands',
      'holy se (vatican city state)',
      'honduras',
      'hong kong',
      'hungary',
      'iceland',
      'india',
      'indonesia',
      'iraq',
      'ireland',
      'isle of man',
      'israel',
      'italy',
      'jamaica',
      'japan',
      'jersey',
      'jordan',
      'kazakhstan',
      'kenya',
      'kiribati',
      'korea, republic of',
      'kosovo',
      'kuwait',
      'kyrgyzstan',
      'lao people\'s democratic republic',
      'latvia',
      'lebanon',
      'lesotho',
      'liberia',
      'libya',
      'liechtenstein',
      'lithuania',
      'luxembourg',
      'macau',
      'macedonia',
      'madagascar',
      'malawi',
      'malaysia',
      'maldives',
      'mali',
      'malta',
      'marshall islands',
      'martinique',
      'mauritania',
      'mauritius',
      'mayotte',
      'mexico',
      'micronesia, federated states of',
      'moldova, republic of',
      'monaco',
      'mongolia',
      'montenegro',
      'montserrat',
      'morocco',
      'mozambique',
      'myanmar',
      'namibia',
      'nauru',
      'nepal',
      'netherlands',
      'netherlands antilles',
      'new caledonia',
      'new Zealand',
      'nicaragua',
      'niger',
      'nigeria',
      'niue',
      'norfolk island',
      'northern mariana islands',
      'norway',
      'oman',
      'pakistan',
      'palau',
      'palestinian territory',
      'panama',
      'papua new guinea',
      'paraguay',
      'peru',
      'philippines',
      'pitcairn',
      'poland',
      'portugal',
      'puerto rico',
      'Qatar',
      'reunion',
      'romania',
      'rusian federation',
      'rwanda',
      'saint barthelemy',
      'saint helena',
      'saint kitts and nevis',
      'saint lucia',
      'saint martin (french part)',
      'saint pierre and miquelon',
      'saint vincent and the grenadines',
      'samoa',
      'san marino',
      'sao tome and principe',
      'saudi arabia',
      'senegal',
      'serbia',
      'seychelles',
      'sierra leone',
      'singapore',
      'slovakia',
      'slovenia',
      'solomon islands',
      'somalia',
      'south africa',
      'south georgia and the south sandwich islands',
      'south sudan',
      'spain',
      'sri lanka',
      'suriname',
      'svalbard and jan mayen islands',
      'swaziland',
      'sweden',
      'switzerland',
      'taiwan',
      'tajikistan',
      'tanzania, united republic of',
      'thailand',
      'timor-leste',
      'togo',
      'tokelau',
      'tonga',
      'trinidad and tobago',
      'tunisia',
      'turkey',
      'turkmenistan',
      'turks and caicos islands',
      'tuvalu',
      'uganda',
      'ukraine',
      'united states',
      'united arab emirates',
      'united kingdom',
      'united states minor outlying islands',
      'uruguay',
      'uzbekistan',
      'vanuatu',
      'venezuela',
      'viet nam',
      'virgin islands, british',
      'virgin islands, u.s.',
      'wallis and futuna islands',
      'western Sahara',
      'yemen',
      'zambia',
      'zimbabwe',
      'other'
    };

    Test.startTest();

    String countryCode1 = new WordpressCountries().getCountryCode(countryName1);

    for (String country : countries) {
      String countryCode = new WordpressCountries()
        .getCountryCode(WordpressTestHelper.toTitleCase(country));
    }

    System.assertEquals('ZZ', countryCode1);

    Test.stopTest();
  }
}