# account-vending

Runs in the management account. Creates a team account in a Control Tower registered OU, so automatic enrolment baselines it on arrival; attaches the GR-08 data residency SCP when the account holds customer data; and sets a monthly budget with alerts at 80% and 100%. Decommission moves the account to Suspended; closing it is a later change, once log retention has passed.
