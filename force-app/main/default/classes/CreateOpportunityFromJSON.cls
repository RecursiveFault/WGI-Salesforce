// Full class with Income_Account__c set on OLIs
public class CreateOpportunityFromJSON {

    public class OpportunityOutput {
        @InvocableVariable(label='Opportunity Id')
        public Id opportunityId;
    }

    @InvocableMethod
    public static List<OpportunityOutput> createOpportunity(List<String> jsonInputs) {
        List<Opportunity> oppsToInsert = new List<Opportunity>();
        List<OpportunityLineItem> lineItemsToInsert = new List<OpportunityLineItem>();
        Map<Integer, List<OpportunityLineItem>> oppIndexToOLIs = new Map<Integer, List<OpportunityLineItem>>();
        List<OpportunityOutput> outputList = new List<OpportunityOutput>();

        Date rateChangeDate = null;
        Event_Registration_Settings__c settings = Event_Registration_Settings__c.getOrgDefaults();
        if (settings != null && settings.Rate_Change_Date__c != null) {
            rateChangeDate = settings.Rate_Change_Date__c;
        }

        Id standardPricebookId = Test.isRunningTest()
            ? Test.getStandardPricebookId()
            : [SELECT Id FROM Pricebook2 WHERE IsStandard = TRUE LIMIT 1].Id;
        Map<String, PricebookEntry> pricebookEntryMap = new Map<String, PricebookEntry>();
        for (PricebookEntry pbe : [SELECT Id, Product2Id, Product2.Name, Product2.Income_Account__c FROM PricebookEntry WHERE Pricebook2Id = :standardPricebookId AND IsActive = TRUE]) {
            pricebookEntryMap.put(pbe.Product2.Name.toLowerCase(), pbe);
        }

        Map<String, List<Event_Product__c>> eventProductMap = new Map<String, List<Event_Product__c>>();
        Map<Id, String> eventNameMap = new Map<Id, String>();
        for (Event_Product__c ep : [SELECT Id, Name, Event__c, Event__r.Name, Product__r.Name, Product__r.Family FROM Event_Product__c WHERE Product__r.IsActive = TRUE]) {
            if (!eventProductMap.containsKey(ep.Event__c)) {
                eventProductMap.put(ep.Event__c, new List<Event_Product__c>());
            }
            eventProductMap.get(ep.Event__c).add(ep);
            eventNameMap.put(ep.Event__c, ep.Event__r.Name);
        }

        Integer oppCounter = 0;
        for (String jsonInput : jsonInputs) {
            if (String.isNotBlank(jsonInput)) {
                try {
                    Map<String, Object> jsonData = (Map<String, Object>) JSON.deserializeUntyped(jsonInput);
                    Opportunity newOpp = new Opportunity();

                    Id accountId = (String) jsonData.get('group_id');
                    Decimal totalPrice = jsonData.containsKey('total_price') ? Decimal.valueOf(jsonData.get('total_price').toString()) : null;
                    Date closeDate = Date.today();

                    newOpp.CloseDate = closeDate;
                    newOpp.Amount = totalPrice;
                    newOpp.AccountId = accountId;

                    String accountName = 'Unknown Account';
                    if (accountId != null) {
                        Account acc = [SELECT Name FROM Account WHERE Id = :accountId LIMIT 1];
                        if (acc != null) {
                            accountName = acc.Name;
                        }
                    }

                    String formattedDate = Datetime.newInstance(closeDate, Time.newInstance(0, 0, 0, 0)).format('yyyy-MM-dd');
                    String namePart = accountName.replace('\'', '’') + ' - ' + formattedDate;
                    if (totalPrice != null) {
                        namePart += ' - $' + String.valueOf(totalPrice.setScale(2));
                    }
                    newOpp.Name = namePart;

                    RecordType oppRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Opportunity' AND DeveloperName = 'Agreement' LIMIT 1];
                    newOpp.RecordTypeId = oppRecordType.Id;

                    String incomingPaymentMethod = (String) jsonData.get('payment_method');
                    if (incomingPaymentMethod == 'Check') {
                        newOpp.Payment_Method__c = 'Purchase Order';
                    } else if (incomingPaymentMethod == 'Credit Card' || incomingPaymentMethod == 'Purchase Order') {
                        newOpp.Payment_Method__c = incomingPaymentMethod;
                    } else if (incomingPaymentMethod != null) {
                        newOpp.Payment_Method__c = 'Purchase Order';
                    }

                    if (newOpp.Payment_Method__c == 'Credit Card') {
                        newOpp.AVSFQB__Generate_Object__c = 'SalesReceipt';
                        newOpp.StageName = 'Posted';
                    } else {
                        newOpp.AVSFQB__Generate_Object__c = 'Invoice';
                        newOpp.StageName = 'Pledged';
                    }

                    newOpp.Pricebook2Id = standardPricebookId;
                    newOpp.npsp__Primary_Contact__c = (String) jsonData.get('contact_id');
                    newOpp.npsp__Notification_Recipient_Contact__c = (String) jsonData.get('contact_id');
                    newOpp.AVSFQB__Billing_Address__c = (String) jsonData.get('address');
                    newOpp.AVSFQB__Billing_City__c = (String) jsonData.get('city');
                    newOpp.AVSFQB__Billing_State__c = (String) jsonData.get('state_province');
                    newOpp.AVSFQB__Billing_Zip__c = (String) jsonData.get('zip_postal_code');
                    newOpp.AVSFQB__Billing_Country__c = (String) jsonData.get('country');
                    newOpp.AVSFQB__Primary_Contact__c = (String) jsonData.get('contact_id');

                    oppsToInsert.add(newOpp);
                    List<OpportunityLineItem> tempOLIs = new List<OpportunityLineItem>();

                    if (jsonData.containsKey('events')) {
                        List<Object> events = (List<Object>) jsonData.get('events');
                        for (Object evtObj : events) {
                            Map<String, Object> evt = (Map<String, Object>) evtObj;
                            String eventId = (String) evt.get('event_id');
                            Boolean includePlus = (Boolean) evt.get('include_pluspass');
                            String eventCSS = ((String) evt.get('event_css')).toLowerCase().replace('-', ' ');
                            //Long regMillis = evt.containsKey('event_late_registration') ? Long.valueOf(evt.get('event_late_registration').toString()) : null;
                            //Date regDate = regMillis != null ? Date.newInstance(1970, 1, 1).addDays((Integer)(regMillis / 86400000)) : null;
                            //Boolean isLateCalc = (rateChangeDate != null && regDate != null && regDate >= rateChangeDate);
                            Long regMillis = evt.containsKey('datetime_of_registration') ? Long.valueOf(evt.get('datetime_of_registration').toString()) : null;
                            Date regDate = regMillis != null ? Date.newInstance(1970, 1, 1).addDays((Integer)(regMillis / 86400000)) : null;
                            Boolean isLate = (rateChangeDate != null && regDate != null && regDate >= rateChangeDate);
                            
                            if (eventProductMap.containsKey(eventId)) {
                                List<Event_Product__c> allProducts = eventProductMap.get(eventId);
                                List<Event_Product__c> cssFiltered = new List<Event_Product__c>();

                                String groupType = '';
                                if (eventCSS.contains('winds')) groupType = 'winds';
                                else if (eventCSS.contains('percussion')) groupType = 'percussion';
                                else if (eventCSS.contains('color guard')) groupType = 'color guard';

                                for (Event_Product__c ep : allProducts) {
                                    String family = (ep.Product__r != null && ep.Product__r.Family != null) ? ep.Product__r.Family.toLowerCase() : '';
                                    if (family == groupType) cssFiltered.add(ep);
                                }

                                Event_Product__c matchedProduct;
                                for (Event_Product__c ep : cssFiltered) {
                                    String name = ep.Product__r.Name.toLowerCase();
                                    Boolean hasPlus = name.contains('pass!');
                                    Boolean hasLate = name.contains('late');

                                    if (includePlus && isLate && hasPlus && hasLate) { matchedProduct = ep; break; }
                                    else if (includePlus && !isLate && hasPlus && !hasLate) { matchedProduct = ep; break; }
                                    else if (!includePlus && isLate && !hasPlus && hasLate) { matchedProduct = ep; break; }
                                    else if (!includePlus && !isLate && !hasPlus && !hasLate) { matchedProduct = ep; break; }
                                }

                                if (matchedProduct != null) {
                                    String key = matchedProduct.Product__r.Name.toLowerCase();
                                    if (pricebookEntryMap.containsKey(key)) {
                                        PricebookEntry pbe = pricebookEntryMap.get(key);
                                        OpportunityLineItem oli = new OpportunityLineItem();
                                        oli.PricebookEntryId = pbe.Id;
                                        oli.Quantity = 1;
                                        oli.TotalPrice = Decimal.valueOf(evt.get('event_price').toString());
                                        oli.Description = eventNameMap.containsKey(eventId) ? 'Registration for: ' + eventNameMap.get(eventId) + ' - ' + groupType : null;
                                        oli.Income_Account__c = pbe.Product2.Income_Account__c;
                                        tempOLIs.add(oli);
                                    }
                                }
                            }
                        }
                    }

                    if (jsonData.containsKey('one_time_fee')) {
                        Decimal oneTimeFee = Decimal.valueOf(jsonData.get('one_time_fee').toString());
                        if (oneTimeFee > 0) {
                            String oneTimeKey = 'processing fee';
                            if (pricebookEntryMap.containsKey(oneTimeKey)) {
                                PricebookEntry pbe = pricebookEntryMap.get(oneTimeKey);
                                OpportunityLineItem oneTimeOLI = new OpportunityLineItem();
                                oneTimeOLI.PricebookEntryId = pbe.Id;
                                oneTimeOLI.Quantity = 1;
                                oneTimeOLI.TotalPrice = oneTimeFee;
                                oneTimeOLI.Description = 'Annual Processing Fee';
                                oneTimeOLI.Income_Account__c = pbe.Product2.Income_Account__c;
                                tempOLIs.add(oneTimeOLI);
                            }
                        }
                    }

                    if (!tempOLIs.isEmpty()) {
                        oppIndexToOLIs.put(oppCounter, tempOLIs);
                    }
                    oppCounter++;

                } catch (Exception e) {
                    System.debug('Error parsing JSON: ' + e.getMessage());
                }
            }
        }   
        
        if (!oppsToInsert.isEmpty()) {
            insert oppsToInsert;

            for (Integer i = 0; i < oppsToInsert.size(); i++) {
                if (oppIndexToOLIs.containsKey(i)) {
                    for (OpportunityLineItem oli : oppIndexToOLIs.get(i)) {
                        oli.OpportunityId = oppsToInsert[i].Id;
                        lineItemsToInsert.add(oli);
                    }
                }
            }

            if (!lineItemsToInsert.isEmpty()) {
                insert lineItemsToInsert;
            }

            for (Opportunity opp : oppsToInsert) {
                OpportunityOutput output = new OpportunityOutput();
                output.opportunityId = opp.Id;
                outputList.add(output);
            }
        }

        return outputList;
    }
}