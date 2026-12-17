enum RecordsViewFlag {
  history,
  drafts,
  discardConfirmation,
  afterDiscard,
  emptyDrafts,
}

/// What the History list shows first when Records is opened from a Home
/// figure: [today] for "Collected today", [verifiedToday] for "Verified
/// entries"; [recent] (the last 7 days, every status) otherwise.
enum RecordsHistoryFocus { recent, today, verifiedToday }
