public class StripeAPIException extends Exception {
  public StripeModel.APIError apiError;

  public StripeAPIException(StripeModel.APIError apiError) {
    this.apiError = apiError;
  }
}