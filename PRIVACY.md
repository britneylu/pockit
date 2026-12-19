# Pockit Privacy Policy

Pockit is a personal expense tracker. This policy explains how Pockit handles your information when you use the app as a guest or with an account.

## Information Pockit uses

- **Account information.** If you create an account, Firebase Authentication processes your email address, account identifier, and the credentials needed to sign you in. If you choose Google or Apple sign-in where offered, the provider supplies the identity information needed to authenticate you, such as a provider identifier and the email address you authorize. Your Google or Apple password stays with that provider.
- **Expenses and preferences.** Pockit uses the amounts, currencies, dates, descriptions, and categories you enter to track expenses and calculate spending totals. For signed-in users, Cloud Firestore stores expenses, saved conversion rates and USD amounts, budgets, custom categories, and preferences so they can sync across devices.
- **Guest data.** Guest expenses and budgets are kept in memory during the current session and may transfer to your account when you sign in. Your guest language preference is saved on your device.
- **Exchange-rate requests.** Pockit sends the selected currency codes to Frankfurter to retrieve rates. The request does not include the amount you entered, your expense description, or your account details. Like other web services, the provider receives connection information such as your IP address.

## Service providers

Pockit uses Firebase Authentication, Cloud Firestore, and Cloud Functions for sign-in, storage, sync, and account deletion. These services may process technical information needed to operate and secure those features. Google and Apple process sign-in information when you choose their respective sign-in options. See [Firebase Privacy and Security](https://firebase.google.com/support/privacy), [Google’s Privacy Policy](https://policies.google.com/privacy), and [Apple’s Privacy Policy](https://www.apple.com/legal/privacy/).

Pockit does not sell your personal information or use your expense data for advertising.

## Retention and deletion

Pockit keeps your synced data while your account is active or until you delete it. You can delete individual expenses in the app. To stop using cloud sync on a device, sign out and use guest mode.

To request deletion of your account and its saved expenses and preferences, open **Account** and tap **Delete account**. You may need to sign in again before confirming. Deleting the app does not delete your cloud account. Service providers may retain limited operational records under their own retention policies.

## Contact

For privacy questions or help with account deletion, contact the developer through the [Pockit issue tracker](https://github.com/britneylu/pockit/issues). The tracker is public. Please omit expense details, credentials, and other personal information.
