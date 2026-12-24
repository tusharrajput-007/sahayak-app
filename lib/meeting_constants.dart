const kMeetingListPageSize = 50;

const kLiveMeetingPollSeconds = 3;

const kRejectReasonMaxLength = 500;

const kLiveStatus = 'LIVE';

const kActionKind = 'ACTION';

const kMeetingStatusLabels = {
  'SCHEDULED': 'Scheduled',
  'LIVE': 'Live',
  'COMPLETED': 'Completed',
  'CANCELLED': 'Cancelled',
  'NOT_HELD': 'Not held',
};

const kBotStatusLabels = {
  'NONE': 'No note-taker',
  'JOINING': 'Note-taker joining',
  'WAITING': 'Waiting to be let in',
  'IN_CALL': 'Note-taker in the call',
  'ENDED': 'Note-taker left',
  'FAILED': 'Note-taker could not join',
};

const kSuggestionKindLabels = {'DECISION': 'Decision', 'ACTION': 'Action item'};

const kNoMeetings = 'No meetings yet';

const kNoTranscript = 'No transcript yet';

const kNoSuggestions = 'No suggestions waiting';

const kNoneApproved = 'None approved yet';

const kNoOwner = 'No owner';

const kNoVideoLink = 'No video link';

const kMeetingsCreatePermission = 'meetings:create';

const kVideoProvider = 'GOOGLE_MEET';

const kDefaultMeetingLength = Duration(hours: 1);

const kDatePickerRange = Duration(days: 365);

const kTitleMaxLength = 255;

const kTitleRequired = 'Title is required.';

const kStateRequired = 'State is required.';

const kDisasterTypeRequired = 'Type of disaster is required.';

const kEndAfterStart = 'End must be after start.';

const kAddMember = 'Add at least one member.';

const kSelectStateFirst = 'Select a state to see its users.';

const kNoUsers = 'No active users found.';

const kNobodyNotified = 'Nobody new was notified.';

const kMeetingScheduled = 'Meeting scheduled.';

const kMeetLinkFailed =
    'Meeting created, but the Google Meet link could not be created.';

const kCannotOpenLink = 'Could not open the meeting link.';

const kMinutesSentPrefix = 'Minutes sent by email to';
const kMinutesLastSent = 'Last sent';
