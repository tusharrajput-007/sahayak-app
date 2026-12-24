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
