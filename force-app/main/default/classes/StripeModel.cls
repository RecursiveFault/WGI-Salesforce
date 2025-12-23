public class StripeModel {
  // Some fields are suffixed with _z
  // These will need to be cleaned prior to sending request

  public static String cleanReservedIdentifiers(String jsonStr) {
    jsonStr = jsonStr.replace('"currency":', '"currency_z":');
    jsonStr = jsonStr.replace('"number":', '"number_z":');
    jsonStr = jsonStr.replace('"object":', '"object_z":');
    jsonStr = jsonStr.replace('"date":', '"date_z":');
    jsonStr = jsonStr.replace('"end":', '"end_z":');
    return jsonStr;
  }

  public class APIError {
    public APIErrorDetails error;
  }

  public class APIErrorDetails {
    public String type;
    public String message;
    public String code;
    public String param;
  }

  public class DeletedObject {
    public Boolean deleted;
    public String id;
  }

  public class ChargeListResponse {
    public String url;
    public Boolean has_more;
    public List<Charge> data;
  }

  public class Charge {
    public String id;
    public Integer amount;
    public Integer amount_refunded;
    public String application;
    public String application_fee;
    public String balance_transaction;
    public Boolean captured;
    public Long created;
    public String currency_z;
    public Customer customer;
    public String description;
    public String destination;
    //public String dispute; //hash type
    public String failure_code;
    public String failure_message;
    //public String fraud_details; //hash type
    public Invoice invoice;
    public Boolean livemode;
    public Map<String, String> metadata;
    public String order;
    public Boolean paid;
    public String receipt_email;
    public String receipt_number;
    public Boolean refunded;
    //public List<RefundResponse> refunds;
    public Source source;
    public String source_transfer;
    public String statement_descriptor;
    public String status;
    public String transfer;
    public PaymentMethod payment_method_details;
  }

  public class PaymentMethod {
    public String type;
    public CardPM card;
    public ACH ach_debit;
  }

  public class CardPM {
    public String brand;
    public String country;
    public Integer exp_month;
    public Integer exp_year;
    public String last4;
  }

  public class ACH {
    public String account_holder_type;
    public String bank_name;
    public String country;
    public String last4;
    public String routing_number;
  }

  public class RefundRequest {
    public String charge;
    public Integer amount;
    public Map<String, String> metadata;
    public String reason;
    public Boolean refund_application_fee;
    public Boolean reverse_transfer;
  }

  public class RefundResponse {
    public String id;
    public Charge charge;
    public Integer amount;
    public String balance_transaction;
    public Long created;
    public String currency_z;
    public String description;
    public Map<String, String> metadata;
    public String reason;
    public String receipt_number;
    public String status;
    public Boolean refund_application_fee;
    public Boolean reverse_transfer;
  }

  public class RefundListResponse {
    public String url;
    public Boolean has_more;
    public List<RefundResponse> data;
  }

  public virtual class Source {
    public String id;
    public String name;
    public Integer exp_month;
    public Integer exp_year;
    public String number_z;
    public String object_z;
    public String cvc;
    public String address_city;
    public String address_country;
    public String address_line1;
    public String address_line1_check;
    public String address_line2;
    public String address_state;
    public String address_zip;
    public String address_zip_check;
    public String brand;
    public String country;
    public String customer;
    //public Customer customer;
    public String cvc_check;
    public String dynamic_last4;
    public String fingerprint;
    public String funding;
    public String last4;
    public Map<String, String> metadata;
    public String recipient;
    public String tokenization_method;
    public String status;
    public String routing_number;
  }

  public class CardSource extends Source {
    // public String id;
    public String object_z;
    public Integer amount;
    public Card card;
    public String client_secret;
    public Long created;
    public String currency_z;
    public String flow;
    public Boolean livemode;
    public Map<String, String> metadata;
    public Owner owner;
    public String statement_descriptor;
    public String status;
    public String type;
    public String usage;
  }

  public class ACHSource extends Source {
    public String type;
    public String currency_z;
    public ACHDebit ach_debit;
    public ACHOwner owner;
    public Mandate mandate;
  }

  public class ACHDebit {
    public String routing_number;
    public String account_number;
    public String type;
    public String country;
  }

  public class ACHOwner {
    public String email;
    public String name;
    public String phone;
    public String verified_address;
    public String verified_email;
    public String verified_name;
    public String verified_phone;
  }

  public class Card {
    public Integer exp_month;
    public Integer exp_year;
    public String last4;
    public String country;
    public String brand;
    public String cvc_check;
    public String funding;
    public String fingerprint;
    public String three_d_secure;
    public String name;
    public String address_line1_check;
    public String address_zip_check;
    public String tokenization_method;
    public String dynamic_last4;
  }

  public class Mandate {
    public String reference;
    public String url;
    public Integer amount;
    public String currency_z;
    public String interval;
    public MandateAcceptance acceptance;
    public String notification_method;
  }

  public class MandateAcceptance {
    public String status;
    public String type;
    public OnlineAcceptance online;
  }

  public class OnlineAcceptance {
    public Long date_z;
    public String ip;
    public String user_agent;
  }

  public class Owner {
    public String address;
    public String email;
    public String name;
    public String phone;
    public String verified_address;
    public String verified_email;
    public String verified_name;
    public String verified_phone;
  }

  public class Customer {
    public String id;
    public Integer account_balance;
    public String business_vat_id;
    public Long created;
    public String currency_z;
    public String default_source;
    public Boolean delinquent;
    public String description;
    //public String discount;
    public String name;
    public String email;
    public String phone;
    public Boolean livemode;
    public Map<String, String> metadata;
    //public String shipping;
    public CustomerSourceList sources;
    public CustomerSubscriptionList subscriptions;
    public Address address;
  }

  public class CustomerSourceList {
    public List<Source> data;
    public Boolean has_more;
    public Integer total_count;
    public String url;
  }

  public class Plan {
    public String id;
    public Integer amount;
    public Long created;
    public String currency_z;
    public String interval;
    public Integer interval_count;
    public Boolean livemode;
    public Map<String, String> metadata;
    public String name;
    public String statement_descriptor;
    public Integer trial_period_days;
  }

  public class SubscriptionResponse {
    public String id;
    public Decimal application_fee_percent;
    public Long billing_cycle_anchor;
    public Boolean cancel_at_period_end;
    public Long created;
    public Long current_period_start;
    public Long current_period_end;
    public Customer customer;
    public String discount;
    public Long ended_at;
    public Boolean livemode;
    public Map<String, String> metadata;
    public Plan plan;
    public Source source;
    public Integer quantity;
    public Long start;
    public String status;
    public Decimal tax_percent;
    public Long trial_end;
    public Integer trial_period_days;
    public Long trial_start;
    public SubscriptionSchedule schedule;
  }

  public class CustomerSubscriptionList {
    public List<CustomerSubscription> data;
    public Boolean has_more;
    public Integer total_count;
    public String url;
  }

  public class CustomerSubscription {
    public String id;
    public Decimal application_fee_percent;
    public Boolean cancel_at_period_end;
    public Long created;
    public Long current_period_start;
    public Long current_period_end;
    public String customer;
    public String discount;
    public Long ended_at;
    public Boolean livemode;
    public Map<String, String> metadata;
    public Plan plan;
    public Source source;
    public Integer quantity;
    public Long start;
    public String status;
    public Decimal tax_percent;
    public Long trial_end;
    public Long trial_start;
    public String schedule;
  }

  public class SubscriptionListResponse {
    public String url;
    public Boolean has_more;
    public List<SubscriptionResponse> data;
  }

  public class SubscriptionRequest {
    public String id;
    public Decimal application_fee_percent;
    public Boolean cancel_at_period_end;
    public Long created;
    public Long current_period_start;
    public Long current_period_end;
    public String customer;
    public String discount;
    public Long ended_at;
    public Boolean livemode;
    public Map<String, String> metadata;
    public String plan;
    public Source source;
    public Integer quantity;
    public Long start;
    public String status;
    public Decimal tax_percent;
    public Long trial_end;
    public Long trial_start;
  }

  public class Shipping {
    public String name;
    public String phone;
    public Address address;
  }

  public class Address {
    public String line1;
    public String city;
    public String country;
    public String line2;
    public String postal_code;
    public String state;
  }

  public class Invoice {
    public String id;
    public Integer amount_due;
    public Integer application_fee;
    public Integer attempt_count;
    public Boolean attempted;
    public String charge;
    public Boolean closed;
    public String currency_z;
    public String customer;
    public Long date_z;
    public String description;
    public String discount;
    public Integer ending_balance;
    public Boolean forgiven;
    public InvoiceLineList lines;
    public Boolean livemode;
    public Map<String, String> metadata;
    public Long next_payment_attempt;
    public Boolean paid;
    public Long period_end;
    public Long period_start;
    public String receipt_number;
    public Integer starting_balance;
    public string statement_descriptor;
    public String subscription;
    public Integer subscription_proration_date;
    public Integer subtotal;
    public Integer tax;
    public Decimal tax_percent;
    public Integer total;
    public Long webhooks_delivered_at;
  }

  public class InvoiceLineList {
    public List<InvoiceLine> data;
    public Boolean has_more;
    public Integer total_count;
    public String url;
  }

  public class InvoiceLine {
    public String id;
    public String object_z;
    public Integer amount;
    public String currency_z;
    public String description;
    public Boolean discountable;
    public Boolean livemode;
    public Map<String, String> metadata;
    public InvoiceLinePeriod period;
    public Plan plan;
    public Boolean proration;
    public Integer quantity;
    public String subscription;
    public String type;
  }

  public class InvoiceLinePeriod {
    public Long start;
    public Long end_z;
  }

  public class SubscriptionSchedule {
    public String id;
    public String object_z;
    public String subscription;
  }

  public class WebhookRequest {
    public Long created;
    public Boolean livemode;
    public String id;
    public String type;
    public String object_z;
    public WebhookData data;
  }

  public class WebhookData {
    public WebhookObject object_z;
  }

  public class WebhookObject {
    public String id;
    public String object_z;
    public String customer;
    public Boolean refunded;
  }

  public class TokenResponse {
    public String id;
    public String object_z;
    public TokenCard card;
    public TokenBankAccount bank_account;
    public String type;
    public Boolean livemode;
    public Boolean used;
  }

  public class TokenCard {
    public String id;
    public String object_z;
    public String brand;
    public String last4;
  }

  public class TokenBankAccount {
    public String id;
    public String object_z;
    public String last4;
    public String routing_number;
  }

  public class BalanceTransaction {
    public String id;
    public Integer amount;
    public String currency_z;
    public String description;
    public Integer fee;
    public List<BalanceTransactionFeeDetails> fee_details;
    public Integer net;
    public String source;
    public String status;
    public String type;
    public String object_z;
    public Integer available_on;
    public Integer created;
    public Decimal exchange_rate;
    public String reporting_category;
  }

  public class BalanceTransactionFeeDetails {
    public Integer amount;
    public String application;
    public String currency_z;
    public String description;
    public String type;
  }
}