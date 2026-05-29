public inherited sharing class SeasonRequirementService {

  public static void handleCreateRequirements(
  List<Season_Requirement__c> newList, 
  Map<Id, Season_Requirement__c> oldMap
  ) {
    Integer judgeReqCt = 0;
    Integer groupReqCt = 0;
    
    if (!newList.isEmpty()) {
      
      List<RequirementInfo> seasonRequirements = new List<RequirementInfo>();
      Set<Id> seasonIds = new Set<Id>();
      Set<String> groupTypes = new Set<String>();
      Set<String> classTypes = new Set<String>();
      
      for (Season_Requirement__c sr : newList) {
        Season_Requirement__c old_sr = oldMap != null && !oldMap.isEmpty() && oldMap.containsKey(sr.Id) ? oldMap.get(sr.Id) : null;
        
        // Create: If the Season Requirement is Active create a Requirement for all Group Seasons that meet the criteria.
        // Update: If the Season Requirement was inactive and is now active, create a requirement for all group seasons that meet the criteria.
        if ((old_sr == null && sr.Is_Active__c) || (old_sr != null && sr.Is_Active__c && !old_sr.Is_Active__c)) {
          RequirementInfo ri = new RequirementInfo(sr);
          seasonRequirements.add(ri);
          if (ri.requirementType == 'Group') {
            seasonIds.add(ri.seasonId);
            groupTypes.addAll(ri.groupTypes);
            classTypes.addAll(ri.classTypes);
            groupReqCt++;
          } else {
            judgeReqCt++;
          }          
        } 
      }
      
      if (groupReqCt > 0) {
        
        if (!seasonIds.isEmpty() && !groupTypes.isEmpty() && !classTypes.isEmpty()) {
          List<Requirement__c> reqsToUpsert = new List<Requirement__c>();
          // Get Group Seasons that meet the criteria specified in the requirements
          for (Group_Season__c gs : [
            SELECT Id, Season__c, Division_Type__c, Division_Class__c, Group__r.a_ConcatName__c
            FROM Group_Season__c 
            WHERE Season__c IN :seasonIds 
            AND Division_Type__c IN :groupTypes
          ]) {
            // Loop through requirements and create a requirement for each one that matches the given criteria
            for (RequirementInfo ri : seasonRequirements) {
              if (ri.requirementType == 'Group' && gs.Season__c == ri.seasonId && ri.groupTypes.contains(gs.Division_Type__c) && (ri.classTypes.size() > 1 || gs.Division_Class__c.contains(ri.classTypes[0]))) {
                Requirement__c req = new Requirement__c();
                req.Name = gs.Group__r.a_ConcatName__c + ' | ' + ri.sr.sr_ConcatName__c;
                req.Group_Season__c = gs.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + gs.Id;
                reqsToUpsert.add(req);
              }
            }
          }
          if (!reqsToUpsert.isEmpty()) {
            upsert reqsToUpsert Unique_Id__c;
            Set<Id> gsIds = new Set<Id>();
            for (Requirement__c r : reqsToUpsert) gsIds.add(r.Group_Season__c);
            syncLmsRequirements(gsIds);
          }
        }
      }

      if (judgeReqCt > 0) {
        List<Judge_Requirement__c> reqsToUpsert = new List<Judge_Requirement__c>();
        // Get all current staff contacts
        for (Contact con : [
          SELECT Id, Name, T_P_Judge__c, Caption_Judge__c, Tabulator__c, Contest_Administrator__c, Announcer__c, WC_Contractor__c, Media__c, Regional_Social__c, OTherStaff__c
          FROM Contact 
          WHERE WGI_Judge_Status__c IN ('Working', 'Non-Working') OR
          (Tabulator__c = TRUE AND Tabulator_Status__c IN ('Working', 'Non-Working')) OR
          (Contest_Administrator__c = TRUE AND Contest_Administrator_Status__c IN ('Working', 'Non-Working')) OR
          (Announcer__c = TRUE AND Announcer_Status__c IN ('Working', 'Non-Working')) OR
          (WC_Contractor__c = TRUE AND WC_Contractor_Status__c IN ('Working', 'Non-Working')) OR
          (Media__c = TRUE AND Media_Status__c IN ('Working', 'Non-Working')) OR
          (Regional_Social__c = TRUE AND Regional_Social_Status__c IN ('Working', 'Non-Working')) OR
          (OtherStaff__c = TRUE AND Other_Status__c IN ('Working', 'Non-Working'))
        ]) {
          // Loop through requirements and create a requirement for each one that matches the given criteria
          for (RequirementInfo ri : seasonRequirements) {
            if (ri.requirementType == 'Judge'){
              //Judges
              if ((ri.isCaptionReq && con.Caption_Judge__c || ri.isTPreq && con.T_P_Judge__c)) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
              //Tabulator
              if (ri.isTabulator && con.Tabulator__c) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
              //Contest Administrator
              if (ri.isContestAdmin && con.Contest_Administrator__c) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
              //Announcer
              if (ri.isAnnouncer && con.Announcer__c) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
              //WC Contractor
              if (ri.isWCContractor && con.WC_Contractor__c) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
              //WC Media
              if (ri.isMedia && con.Media__c) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
              //Regional Social
              if (ri.isRegionalSocial && con.Regional_Social__c) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
              //Other
              if (ri.isOther && con.OtherStaff__c) {
                Judge_Requirement__c req = new Judge_Requirement__c();
                req.Name = con.Name + ' | ' + ri.sr.Name;
                req.Judge__c = con.Id;
                req.Requirement_Source__c = ri.requirementId;
                req.Unique_Id__c = ri.requirementId + ':' + con.Id;
                reqsToUpsert.add(req);
                continue;
              }
            }
          }
        }
        if (!reqsToUpsert.isEmpty()) {
          for(integer i=0;i<reqsToUpsert.size();i++) {
              Judge_Requirement__c reqi = reqsToUpsert.get(i);
              for(integer j=0;j<reqsToUpsert.size();j++) {

                Judge_Requirement__c reqj = reqsToUpsert.get(j); 
                if(reqi.Name.equals(reqj.Name) && i!=j) {
                 reqsToUpsert.remove(j); 
                 system.debug('REMOVED REQUIREMENT by DUPE::'+j);  
              }
            }
          }
          upsert reqsToUpsert Unique_Id__c;
        }
      }
    }
  }

  /**
   * When a new Group_Season is created, distribute any already-active Season_Requirements
   * that match its season, division type, and division class.
   */
  public static void handleNewGroupSeasons(List<Group_Season__c> newGroupSeasons) {
    Set<Id> seasonIds = new Set<Id>();
    Set<Id> gsIds = new Set<Id>();
    for (Group_Season__c gs : newGroupSeasons) {
      if (gs.Season__c != null) seasonIds.add(gs.Season__c);
      gsIds.add(gs.Id);
    }
    if (seasonIds.isEmpty()) return;

    List<Season_Requirement__c> activeReqs = [
      SELECT Id, sr_ConcatName__c, Season__c, Requirement_Type__c, Division_Type__c, Division_Class__c
      FROM Season_Requirement__c
      WHERE Season__c IN :seasonIds
        AND Is_Active__c = true
        AND Requirement_Type__c = 'Group'
    ];
    if (activeReqs.isEmpty()) return;

    // Re-query to get the Group name — not populated in trigger context
    List<Group_Season__c> groupSeasons = [
      SELECT Id, Season__c, Division_Type__c, Division_Class__c, Group__r.a_ConcatName__c
      FROM Group_Season__c
      WHERE Id IN :gsIds
    ];

    List<Requirement__c> reqsToUpsert = new List<Requirement__c>();
    for (Group_Season__c gs : groupSeasons) {
      for (Season_Requirement__c sr : activeReqs) {
        if (gs.Season__c != sr.Season__c) continue;
        RequirementInfo ri = new RequirementInfo(sr);
        if (!ri.groupTypes.contains(gs.Division_Type__c)) continue;
        if (ri.classTypes.size() <= 1 && !gs.Division_Class__c.contains(ri.classTypes[0])) continue;
        Requirement__c req = new Requirement__c();
        req.Name = gs.Group__r.a_ConcatName__c + ' | ' + sr.sr_ConcatName__c;
        req.Group_Season__c = gs.Id;
        req.Requirement_Source__c = sr.Id;
        req.Unique_Id__c = sr.Id + ':' + gs.Id;
        reqsToUpsert.add(req);
      }
    }
    if (!reqsToUpsert.isEmpty()) {
      upsert reqsToUpsert Unique_Id__c;
      syncLmsRequirements(gsIds);
    }
  }

  public static void syncLmsRequirements(Set<Id> gsIds) {
    if (gsIds == null || gsIds.isEmpty()) return;

    List<Requirement__c> reqs = [
      SELECT Id, Status__c, Group_Season__c
      FROM Requirement__c
      WHERE Group_Season__c IN :gsIds
        AND Requirement_Source__r.Action__c = 'Staff LMS Completion'
    ];
    if (reqs.isEmpty()) return;

    Map<Id, List<Staff_Members__c>> staffByGs = new Map<Id, List<Staff_Members__c>>();
    for (Staff_Members__c sm : [
      SELECT Id, Group_Season__c, Learning_Status__c, Group_Approval__c, Removed__c
      FROM Staff_Members__c
      WHERE Group_Season__c IN :gsIds
    ]) {
      if (!staffByGs.containsKey(sm.Group_Season__c)) {
        staffByGs.put(sm.Group_Season__c, new List<Staff_Members__c>());
      }
      staffByGs.get(sm.Group_Season__c).add(sm);
    }

    List<Requirement__c> toUpdate = new List<Requirement__c>();
    for (Requirement__c req : reqs) {
      List<Staff_Members__c> staffList = staffByGs.get(req.Group_Season__c);
      Boolean isComplete = staffList != null && !staffList.isEmpty();
      if (isComplete) {
        for (Staff_Members__c sm : staffList) {
          Boolean satisfies = sm.Removed__c
            || (sm.Learning_Status__c == 'passed'
                && (sm.Group_Approval__c == 'LMS Approved' || sm.Group_Approval__c == 'User-Submission'));
          if (!satisfies) { isComplete = false; break; }
        }
      }
      String newStatus = isComplete ? 'Complete'
        : (req.Status__c == 'Complete' ? 'Returned' : 'Incomplete');
      if (req.Status__c != newStatus) {
        toUpdate.add(new Requirement__c(Id = req.Id, Status__c = newStatus));
      }
    }
    if (!toUpdate.isEmpty()) update toUpdate;
  }

  private class RequirementInfo {
    private Season_Requirement__c sr;
    private Id seasonId;
    private Id requirementId;
    private String requirementType;
    private Boolean isTPreq;
    private Boolean isCaptionReq;
    private Boolean isTabulator;
    private Boolean isContestAdmin;
    private Boolean isAnnouncer;
    private Boolean isWCContractor;
    private Boolean isMedia;
    private Boolean isRegionalSocial;
    private Boolean isOther;
    private List<String> groupTypes;
    private List<String> classTypes;
    
    private RequirementInfo(Season_Requirement__c sr) {
      this.sr = sr;
      this.seasonId = sr.Season__c;
      this.requirementId = sr.Id;
      this.requirementType = sr.Requirement_Type__c;
      this.isTPreq = sr.T_P_Judges__c;
      this.isCaptionReq = sr.Caption_Judges__c;
      this.isTabulator = sr.Tabulator__c;
      this.isContestAdmin = sr.Contest_Administrator__c;
      this.isAnnouncer = sr.Announcer__c;
      this.isWCContractor = sr.WC_Contractor__c;
      this.isMedia = sr.WC_Media_Team__c;
      this.isRegionalSocial = sr.Regional_Social__c;
      this.isOther = sr.OtherStaff__c;
      if (sr.Requirement_Type__c == 'Group') {
        this.groupTypes = new List<String>();
        if (this.sr.Division_Type__c?.contains('Color Guard')) {
          this.groupTypes.add('Color Guard');
        }
        if (this.sr.Division_Type__c?.contains('Percussion')) {
          this.groupTypes.add('Percussion');
        }
        if (this.sr.Division_Type__c?.contains('Winds')) {
          this.groupTypes.add('Winds');
        }
        this.classTypes = new List<String>();
        if (this.sr.Division_Class__c?.contains('Independent')) {
          this.classTypes.add('Independent');
        }
        if (this.sr.Division_Class__c?.contains('Scholastic')) {
          this.classTypes.add('Scholastic');
        }
      }
    }
  }
}