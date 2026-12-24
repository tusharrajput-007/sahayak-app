const kTaskStatuses = ['NEW', 'ACKNOWLEDGED', 'IN_PROGRESS', 'BLOCKED', 'DONE'];

const kTaskStatusLabels = {
  'NEW': 'New',
  'ACKNOWLEDGED': 'Acknowledged',
  'IN_PROGRESS': 'In progress',
  'BLOCKED': 'Blocked',
  'DONE': 'Done',
};

const kTaskActionLabels = {
  'ACKNOWLEDGED': 'Acknowledge',
  'IN_PROGRESS': 'In progress',
  'BLOCKED': 'Blocked',
  'DONE': 'Done',
};

const kUnblockLabel = 'Unblock · in progress';

const kBlockedStatus = 'BLOCKED';

const kDoneStatus = 'DONE';

const kAllAssignees = 'all';

const kMeAssignee = 'me';

const kTaskTitleMinLength = 3;

const kTaskTitleMaxLength = 200;

const kTaskDescriptionMaxLength = 1000;

const kTaskNoteMaxLength = 500;

const kBlockedReasonMinLength = 3;

const kTaskCommentMaxLength = 500;

const kDefaultTaskDue = Duration(hours: 1);

const kNoTasks = 'No tasks yet';

const kNoTasksHere = 'No tasks';

const kNoneAssignedHere = 'None assigned here';

const kNoComments = 'No comments yet.';

const kTaskTitleTooShort = 'Title must be at least 3 characters.';

const kDepartmentRequired = 'Department is required.';

const kDistrictRequired = 'District is required.';

const kOwnerRequired = 'Owner is required.';

const kDeadlineInFuture = 'The deadline must be in the future.';

const kOwnerTold = 'was told by SAHAYAK Notifications and email.';

const kBlockedReasonHint =
    'Say what is stopping the work. The reason shows on the card.';

const kDoneNoteHint = 'Add a short note on what was done (optional).';
