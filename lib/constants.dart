import 'package:material_ui/material_ui.dart';

const kBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://sahayak-tushar.internal.veldev.com/api',
);

const kAppColour = Colors.indigo;

const kTitleStyle = TextStyle(
  fontSize: 32.0,
  fontWeight: FontWeight.bold,
  color: kAppColour,
);

const kSubtitleStyle = TextStyle(fontSize: 16.0, color: Colors.grey);

const kErrorStyle = TextStyle(fontSize: 14.0, color: Colors.red);

const kFooterStyle = TextStyle(fontSize: 12.0, color: Colors.grey);

const kInputDecoration = InputDecoration(border: OutlineInputBorder());

const kFieldGap = SizedBox(height: 16.0);

const kSomethingWentWrongMessage = 'Something went wrong. Please try again.';

const kRefreshCookieName = 'eeoc_refresh';

const kRefreshCookieKey = 'refreshCookie';

const kSessionEndedMessage = 'Your session has ended. Please log in again.';

const kNoReports = 'No reports yet';

const kIncidentStatusLabels = {
  'OPEN': 'ACTIVE',
  'AWAITING_APPROVAL': 'AWAITING APPROVAL',
  'CLOSED': 'CLOSED',
  'CANCELLED': 'CANCELLED',
};

const kHeadingStyle = TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold);

const kNumberStyle = TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold);

const kSmallGreyStyle = TextStyle(fontSize: 13.0, color: Colors.grey);

const kBadgeStyle = TextStyle(
  fontSize: 12.0,
  fontWeight: FontWeight.bold,
  color: Colors.red,
);
