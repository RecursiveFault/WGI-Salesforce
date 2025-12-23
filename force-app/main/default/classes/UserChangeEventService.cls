public class UserChangeEventService {

    public static void syncEmail(List<String> Ids) {
        User usr = [SELECT ContactId,Email FROM User WHERE Id IN :Ids];
 
        Contact cont = [SELECT Id,Email FROM Contact WHERE Id = :usr.ContactId];

        if(cont.Email != usr.Email) {

            cont.Email = usr.Email;

            update cont;
        }

    }
}