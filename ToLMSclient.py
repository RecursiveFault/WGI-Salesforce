from exceedlms_api import ExceedLMSClient
from simple_salesforce import Salesforce


class Client(ExceedLMSClient):

    def __init__(self, sf: Salesforce, *args, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self.sf = sf


def connect_salesforce(
    username: str,
    password: str,
    security_token: str,
    domain: str = "login",          # use "test" for sandboxes
) -> Salesforce:
    """
    Connect to a Salesforce org using username/password + security token.

    For sandboxes pass domain="test".
    Returns a ready-to-use simple_salesforce.Salesforce instance.
    """
    return Salesforce(
        username=username,
        password=password,
        security_token=security_token,
        domain=domain,
    )


if __name__ == "__main__":
    sf = connect_salesforce(
        username="user@example.com",
        password="yourpassword",
        security_token="yoursecuritytoken",
        domain="login",             # change to "test" for sandboxes
    )

    client = Client.from_test_token("your_lms_test_token", sf=sf)
