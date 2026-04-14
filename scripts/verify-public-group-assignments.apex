// Verifies that all Experience Cloud users are assigned to exactly the public groups they should be.
// Mirrors the logic in ContactPublicGroupRecalculateService.processPublicGroups().
// Outputs MISSING (should be assigned but isn't) and EXTRA (assigned but shouldn't be) per user.

Map<String, Id> publicGroupMap = new Map<String, Id>();
Map<Id, String> publicGroupIdToNameMap = new Map<Id, String>();
for (Group pg : [
    SELECT Id, DeveloperName
    FROM Group
    WHERE DeveloperName IN (
        'Directors_Color_Guard', 'Directors_Percussion', 'Directors_Winds',
        'Judges_Color_Guard', 'Judges_Percussion', 'Judges_Winds'
    )
]) {
    publicGroupMap.put(pg.DeveloperName, pg.Id);
    publicGroupIdToNameMap.put(pg.Id, pg.DeveloperName);
}

// Scope to contacts linked to 2026 Group Seasons
Set<Id> season2026ContactIds = new Set<Id>();
for (Group_Season__c gs : [
    SELECT Primary_Contact__c, Secondary_Contact__c, Financial_Contact__c
    FROM Group_Season__c
    WHERE Season__r.Name LIKE '%2026%'
]) {
    if (gs.Primary_Contact__c != null)   season2026ContactIds.add(gs.Primary_Contact__c);
    if (gs.Secondary_Contact__c != null) season2026ContactIds.add(gs.Secondary_Contact__c);
    if (gs.Financial_Contact__c != null) season2026ContactIds.add(gs.Financial_Contact__c);
}

// Load contacts with an Experience Cloud user
Map<Id, Id> contactToUserMap = new Map<Id, Id>();
Map<Id, Set<String>> contactExpectedGroupsMap = new Map<Id, Set<String>>();
for (Contact c : [
    SELECT Id, Experience_Cloud_User__c, Judge_Public_Group_Access__c
    FROM Contact
    WHERE Id IN :season2026ContactIds
      AND Experience_Cloud_User__c != null
      AND Experience_Cloud_User__r.IsActive = true
]) {
    contactToUserMap.put(c.Id, c.Experience_Cloud_User__c);
    contactExpectedGroupsMap.put(c.Id, new Set<String>());

    // Judge group access is stored as a semicolon-separated field
    if (c.Judge_Public_Group_Access__c != null) {
        for (String g : c.Judge_Public_Group_Access__c.split(';')) {
            contactExpectedGroupsMap.get(c.Id).add(g.trim());
        }
    }
}

// Determine expected director groups from active Group_Seasons
for (Group_Season__c gs : [
    SELECT Primary_Contact__c, Secondary_Contact__c, Financial_Contact__c, Division_Type__c
    FROM Group_Season__c
    WHERE Season__r.Start_Date__c <= TODAY
      AND Season__r.End_Date__c > TODAY
      AND (
          Primary_Contact__c   IN :contactToUserMap.keySet()
          OR Secondary_Contact__c IN :contactToUserMap.keySet()
          OR Financial_Contact__c IN :contactToUserMap.keySet()
      )
]) {
    String directorGroup;
    if      (gs.Division_Type__c == 'Color Guard') directorGroup = 'Directors_Color_Guard';
    else if (gs.Division_Type__c == 'Percussion')  directorGroup = 'Directors_Percussion';
    else if (gs.Division_Type__c == 'Winds')       directorGroup = 'Directors_Winds';
    else continue;

    for (Id contactId : new List<Id>{
        gs.Primary_Contact__c, gs.Secondary_Contact__c, gs.Financial_Contact__c
    }) {
        if (contactId == null || !contactToUserMap.containsKey(contactId)) continue;
        contactExpectedGroupsMap.get(contactId).add(directorGroup);
    }
}

// Load actual current group memberships
Map<Id, Set<String>> userActualGroupsMap = new Map<Id, Set<String>>();
for (GroupMember gm : [
    SELECT GroupId, UserOrGroupId
    FROM GroupMember
    WHERE GroupId IN :publicGroupMap.values()
      AND UserOrGroupId IN :contactToUserMap.values()
]) {
    if (!userActualGroupsMap.containsKey(gm.UserOrGroupId)) {
        userActualGroupsMap.put(gm.UserOrGroupId, new Set<String>());
    }
    userActualGroupsMap.get(gm.UserOrGroupId).add(publicGroupIdToNameMap.get(gm.GroupId));
}

// Compare expected vs actual
Integer missingCount = 0;
Integer extraCount = 0;
for (Id contactId : contactToUserMap.keySet()) {
    Id userId = contactToUserMap.get(contactId);
    Set<String> expected = contactExpectedGroupsMap.get(contactId);
    Set<String> actual   = userActualGroupsMap.containsKey(userId)
        ? userActualGroupsMap.get(userId) : new Set<String>();

    for (String g : expected) {
        if (!actual.contains(g)) {
            System.debug('MISSING | Contact: ' + contactId + ' | User: ' + userId + ' | Group: ' + g);
            missingCount++;
        }
    }
    for (String g : actual) {
        if (!expected.contains(g)) {
            //System.debug('EXTRA   | Contact: ' + contactId + ' | User: ' + userId + ' | Group: ' + g);
            extraCount++;
        }
    }
}

System.debug('=== SUMMARY: ' + missingCount + ' missing, ' + extraCount + ' extra ===');
