# EERL mobile design rules

Read this before you design a new screen or change an old one. It covers every role and all four projects (`@main`, `@driver-ps`, `@iec`, `@customer`) on iPhone, iPad, Android phone and Android tablet.

**Last updated:** 1 Jan 2027. The admin panel has its own version: `docs/design/admin-design-rules.html`.

## How to use this file

1. Find the page type in section 1 and keep its order.
2. Build it from the shared widgets in section 2. Do not draw your own copy.
3. Take colours, text and sizes from sections 3 to 5. Do not type colour codes in a screen.
4. Go through the checklist in section 9 before the work is called done.

- What the user asks for in the current request comes before these rules.
- A new design keeps the logic, callbacks, text meaning and test `Key`s of the old screen unless the user asks to change them.
- Old screens that break a rule are fixed when they are next redesigned, not all at once.
- If a new screen needs something that is not here, add it to the shared widgets and to this file, so the next screen can use it.

## 1. Page types

**Detail screen**, top to bottom:

1. Header: back button, title, record number or date under it
2. Status banner in the status colour, with the reject reason and remarks inside it
3. The one main figure, large: an amount, a weight or a count
4. Facts in a grid, small label above the value
5. Notes, photos, then history
6. Action buttons pinned at the bottom

**List screen:** header, search, status filters, then cards. Each card has a status strip on its left edge, the name or number, one or two key facts, and a status chip. The whole card opens the detail. Leave search out when the list is always short.

**Home**, the same order for every role:

1. Header: "Welcome back", date and place
2. Role card, only when the user has more than one role
3. Online status card
4. Summary counts in one row
5. Modules as a compact icon grid, four to a row

**Form or select screen:** header, the instruction in full under it, the fields or choice rows, then one main button pinned at the bottom.

**Long form** (many fields, such as Register a source): one white card per topic, each with its icon, its name and a tick that turns green once that card is filled. One line over the main button names the cards still to fill. Optional parts are folded away in the last card. Two fields stand side by side on a tablet.

## 2. Shared widgets to use

Main app widgets are in `lib/shared/widgets/`, except the two role cards: `lib/features/role_switcher/widgets/active_role_switch_card.dart` and `lib/features/home/widgets/role_switch_card.dart`. The two modules may use them as well.

| Need | Use |
| --- | --- |
| Page with a pinned button | `AppDetailBody` (`onRefresh` for pull to refresh), `AppDetailHeader`, `AppDetailActionBar` |
| Status banner, main figure, small facts | `AppDetailStatusBanner`, `AppDetailHero`, `AppDetailChip` |
| White card, facts grid, photos | `DetailSection`, `DetailSectionCardShell`, `DetailInfoGrid`, `DetailPhotoStrip` |
| Notes and history | `AppDetailNote`, `AppDetailTimeline` |
| Status strip on a list card | `StatusAccent` with `StatusAccentColors` |
| Online / Offline and Sync Now | `AppOnlineStatusCard` |
| Pull to refresh on a Home or a list | `AppPullToRefresh` (`lib/shared/widgets/app_pull_to_refresh.dart`): wrap the body; any up-and-down list inside can be pulled, also one too short to scroll. In `@driver-ps` pass `pullToRefresh: true` to `OutboundLiveBuilder`. It sends the outbox, then downloads (`/bootstrap`). Not on a form |
| Summary counts in one row on a Home | `DashboardCountRow` of `DashboardCountTile` (`lib/shared/widgets/dashboard/dashboard_count_tile.dart`): icon, figure, short label; a weight shrinks to fit. `@iec`'s `IecCountTile` is this tile |
| Modules as an icon grid on a Home | `DashboardActionGrid` of `DashboardActionItem` (`dashboard_action_grid.dart`): the icon in its colour on a 12% tint, the name under it, an amber count badge when something waits. Four to a row; a Home with six modules uses three on a phone and six on a tablet |
| Status strip on a dashboard card | `DashboardCard(accent: colour)` |
| Role card on Home | `ActiveRoleSwitchCard`; on the Collection homes `RoleSwitchCard` |
| Photo field on a form | `AppPhotoCapture` |
| Show a saved or server photo | `CachedAppImage`, full size with `AppImagePreviewDialog` |
| Label with a red star | `AppRequiredText` |
| Long form in `@iec` | `IecFormSection` (topic card), `IecFieldPair` (two fields on a tablet), `IecChipField` (short answers) |
| Choice row and tick in `@iec` | `IecChoiceRow`, `IecTick` |
| Failed load with Retry | `AppLoadErrorView` |
| Empty-state drawing (worker and bin) | `AppEmptyIllustration` (`opacity: .3` for a list that is only empty for now) |
| Date under a field | `DashboardPickerBox` (`placeholder: true` while empty) with `DashboardDatePicker` (`closedDays` get a red dot, `blockedDays` are grey, `onDisabledTap` says why) |
| Header bell | `AppUnreadBell` (grey round background; pass `cool50` on a Home or Profile header; `unread: false` hides the red dot). On `DashboardAppBar` pass `notificationUnread` |
| Header bell of the Collection Agent and Supervisor | `AppNotificationBell` (`lib/features/notifications/widgets/app_notification_bell.dart`): the unread count of the active role as a number (`99+` at most, nothing at 0), and the tap that opens Notifications. On the bottom-bar tabs, last in the header's actions (after a filter or the language); pass `cool50` on a green header. Not on the supervisor's Collection History: Select has the bell's place there (30 Dec, the user's decision) Do not draw another bell, dot or count in a screen |
| Yes / no question | `AppConfirmationDialog` |
| Actions and Account part of a Profile | `ProfileActionsSection` (`lib/features/profile/widgets/`): Sync Data, Export Outbox, App Lock, Logout, Delete Account. A role gives only its sync and logout popups |
| Short message after an action (toast bar) | `AppSnackbar` or `AppTopNotification` in `@main`, `ModuleToast` in `@driver-ps` and `@iec`, `AppSnackbar` in `@customer`. All three draw the same bar. See section 8 |

All the `AppDetail…` and `Detail…` widgets come from one import: `lib/shared/widgets/detail/app_detail_kit.dart`.

In `@driver-ps`, also use what is in `lib/core/widgets/`: `ModuleDetailPage` for a detail screen, `ModulePage`, `ModuleButton`, `ModuleEmptyState`, `ModuleToast`, and `showModuleSheet` / `showModulePopup`.

## 3. Colours

Files: `lib/core/theme/app_colors.dart` and `lib/core/theme/app_status_colors.dart`. The driver module's other colours are in `DriverColors`.

**Status: one meaning, one colour, in the list, chip, filter, count and detail.**

| Status | Strip, dot, solid badge | Words and icons | Background |
| --- | --- | --- | --- |
| Pending, waiting, in progress, follow-up due, unassigned | `AppStatusColors.pending` `#F9AE00` | `pendingText` `#9A5B00` | chip `pendingSoft` `#FFF2C6`, card `pendingSurface` `#FFFBEB` |
| Approved, verified, completed, active | `primary500` `#39AE51` | `primary600` `#2E9E45` | `primary50` `#F2FBF3` |
| Rejected, declined, missed | `red600` `#E22424` | `red600` `#E22424` | `red50` `#FEF2F2` |
| On the way, dispatched | `secondary500` `#357AC2` | `secondary500` | 8% tint of it |
| Cancelled, closed, offline, draft | `neutral400` `#888888` | `neutral500` `#6D6D6D` | `cool100` `#F2F5F5` |

- On a detail screen pass an `AppDetailTone`; it picks all of these for you.
- Never write a pending word in bright amber `#F9AE00`: it is hard to read. Use `pendingText`.
- Never use red or reddish orange for pending. Red means rejected.
- Always show the status word too, not the colour alone.
- A priority (High, Normal, Low) is not a status. Do not style it like a pending chip.
- The driver's stop lists have agreed colours of their own: next stop blue, 0 kg slate, cancelled by the source purple, missed red. Keep them.
- A trip's status comes from `TripStatusTone` (`pickup_supervisor/lib/core/widgets/trip_status_style.dart`) on Home, Trips plan, Routes and Trip details: planned purple, on route blue, at the warehouse and being checked amber, approved green, cancelled red, switched off grey. Do not pick these colours in a screen.
- A picked status filter chip takes the soft colour and outline of its status; only All is solid green.

**Everything else**

| Use | Colour |
| --- | --- |
| Page background | `backgroundColor` `#FAFAF8` |
| Cards and fields | `neutral50` (white) |
| Main button, selected border, tick | `primary500` `#39AE51` |
| Selected row background | `primary50` `#F2FBF3` |
| Titles and values | `neutral950` `#111213` |
| Second line, dates | `neutral600` `#5D5D5D` |
| Small labels | `neutral500` `#6D6D6D` |
| Card border, divider | `cool200` `#E6EBEE` |
| Field border | `cool300` `#D3DBDF` |
| Field error | `red500` `#F43F3F` |

**Module icons:** the icon in its own colour on a 12% tint of it. Tasks and approvals orange, transfers and agents blue, requests yellow, records and stock purple, materials and MRF people orchid, verification, wallet and ragpickers green.

## 4. Text

Font: Manrope, through `AppTextStyles`. In `@driver-ps` use `DriverTextStyles`, or the font does not load.

| Use | Style |
| --- | --- |
| Screen title, main figure | `semiboldH6_20` |
| Section title on Home | `semiboldH7_18` |
| Card title, item name | `semiboldH8_16` |
| Value | `semiboldH9_14` |
| Button | `boldH8_14` or `semiboldH9_14` |
| Description, field label | `mediumSH8_14` |
| Small label, date, chip | `mediumSH9_12` |

- Nothing smaller than 12.
- Sentence case for new text, not all capitals.
- The header keeps one line for the title and one for the subtitle. Put a longer instruction under the header, where it can wrap.
- Names wrap to two lines, then end with "…". Amounts and weights shrink to fit; they are never cut.
- Every word comes from the language files in English, Hindi and Gujarati: `lib/l10n` in each project. Use one word for one thing on every screen.

## 5. Sizes and spacing

| Part | Size |
| --- | --- |
| Side margin | 20 |
| Above the header of a bottom-bar tab (Collection Agent, Supervisor) | `AppScreenHeaderMetrics.tabTopInset` (8), sides 20: title and bell stay in place when the tab changes |
| Under the header / between cards | 16 / 12 |
| Card | corners 14, padding 14, shadow `HomeStyles.cardShadow` |
| Status strip | 4 wide |
| Back button | 40 square, corners 12 |
| Main button | 52 high, corners 12 |
| Field | 55 high, corners 10, label 6 above; on a long form 48 (`compact: true`) |
| Choice row | 64 high at least, corners 14, 40 icon, 22 tick |
| Photo field | 56 row when empty, 64 squares with photos |
| Anything you tap | 44 high at least. A pill drawn smaller gets it from `DashboardTapArea`; the remove button of a photo has it in `AppPhotoCapture` |
| Icons | outline style, 1.7 line at the size drawn. A small icon enlarged gets thicker: for a clock at 18 to 24 px use `SharedIcons.clockLarge`, not the 14 px `waiting` or `clock` |

Keep it compact: no large empty boxes, no picture cards where an icon row is enough.

## 6. Phone and tablet

- The app is portrait only, on phones and tablets.
- Widths come from `AppLayout` (`DriverLayout` in `@driver-ps`, `IecLayout` in `@iec`, `CustomerLayout` in `@customer`): page 840, bottom sheet 640, dialog 560, always centred.
- The page, its header and its bottom button line up at the same width.
- `DetailInfoGrid` shows 2 columns, 3 from 560 and 4 from 900. Use it instead of setting columns yourself.
- Keep content clear of the notch, home bar and keyboard (`SafeArea`, and a page that scrolls).
- After adding a file to an asset folder that is already in `pubspec.yaml`, delete `build/unit_test_assets` before `flutter test`: the test bundle is not rebuilt for it, and the icon shows blank (`test/core/shared_icons_test.dart` catches this for shared icons).
- A plugin or camera feature must work on all four device types, with a fallback where one lacks the hardware.

## 7. Forms

- Every required field has a star after its label, always `red600` (`#E22424`), never black or another red. Use the shared label, not a hand-written `' *'`: `AppRequiredText(text, required: true)`, `AppLabeledDropdown(requiredField: true)`, `AppPhotoCapture(isRequired: true)` and `DashboardFieldLabel` in `@main` and `@iec`; `ModuleFieldLabel(text, required: true)` in `@driver-ps`.
- The star follows the save rule. A field needed only in one case (the note with "Other") gets its star only then; an optional field never has one. A box without a label puts the star in its hint.
- Active field: green border, 1.5. Error: red border and one short message under the field. An error about typed text shows when the person leaves the field, not from the first letter, and goes as soon as it is right (`IecErrorOnLeave` in `@iec`).
- A picked row gets a light green background, a green border and a tick. Fields that belong to it open inside it.
- Up to five short answers are pills in sight, 44 high, so one tap picks one. Long answers or longer lists stay a dropdown.
- Three short choices with icons (Cash, UPI, Pending) stay in one row on every phone: the icon over the word, 60 high, the picked one light green with a green border, green words and a small tick in its corner.
- A step form keeps its header pinned in one 44 high row: back button, small step circles (28, `CollectionStepIndicator(compact: true)`) and, where weights are typed, the scale button (`BluetoothScaleButton`: grey when off, green with the live weight when connected, red on an error; a tap opens the scales). A thin `cool200` line sits under the header.
- What was chosen on an earlier step shows as one grey line (44 high) at the top of the next step: an icon and the value on a phone, the word and the value from 480 wide, and an edit pencil at the end.
- A form step with many repeated cards (the items of a collection): each card puts its name, unit and rate in one band at the top with its total on the right, and turns green with a tick once filled. One line over the main button says how many are filled and the total.
- Tapping inside a field must not unselect its row.
- A list the person builds (the items of a collection) ends with an "Add …" row: 55 high, light green with a green border, a plus icon and the text in green. It opens a sheet to pick from (search, tabs, rows with the picture); rows already added show a tick and "Added" and cannot be picked again. Each added card has a red delete icon (44 × 44) in its header. Delete asks first (`AppConfirmationDialog`, red button) only when the card holds typed values or photos; an empty card goes at once. With nothing added yet, one short sentence above the row says what to do.
- The keyboard stays open while someone types. What is around a field must keep the same shape when its error, hint or counter comes and goes: add the message after the field (`if (error != null) ...`), never wrap the field only when there is one, and never use the typed text in its `Key`.
- A code (OTP) is one field drawn as boxes: `OtpInput`. Never one field per digit, which closes and reopens the keyboard at every digit.
- A popup or sheet with a field moves up with the keyboard: `showModulePopup` and `showModuleSheet` already do.
- The main button stays grey until the form is valid, and shows a spinner and ignores taps while saving.
- Photos go through `ImageCompressor`, which keeps them under 5 MB.

## 8. Behaviour

- Show an action only when it can be used. Sync Now shows only when the phone is online and the outbox has entries.
- With one role, Home does not show the role name or Switch Role.
- Every Home count opens its list, already filtered to what it counted. The count and the list must match.
- Ticking several rows of a list (Collection History): a round Select button in the header, grey when off, green with a ✕ while ticking; a light green bar over the list with Select all, the count and Cancel, and one line that says what to do next; the ticked card is light green with a green border; the buttons for the ticked rows are pinned at the bottom with their count.
- One green main button per screen. Other actions are outlined. Reject and delete are red.
- Every list handles loading, empty (an icon and one clear sentence), error (with Retry) and offline.
- Every Home and every list can be pulled down to refresh; a list pushed over Home shows what the refresh brought without being closed and opened again.
- The same thing looks and reads the same for every role. Change the shared widget, not one role's copy.
- Toast bar: one bar for every role. It slides down from the top, stays 3 seconds and slides back up, also on ✕. Icon, colour, layout and time are fixed. A screen gives only the title and the subtitle.
  - Green tick: saved, sent, approved, reactivated, switched on.
  - Red stop sign: rejected, declined, cancelled, deactivated, removed, switched off, not saved, wrong input.
  - Blue i: only something to know ("Coming Soon").
  - Title: the module and what happened, 2 to 4 words ("Expense Approved!", "Route Not Saved"). Never only "Success" or "Error". Subtitle: one sentence with the name, number or reason.
  - Never use a plain `SnackBar`; a test fails when one comes back. If the screen closes before the message, take `AppTopNotification.overlayOf(context)` first and call `showOn`.
- In the modules, load images and icons with their package (`package: driverAssetPackage` in `@driver-ps`, `IecAssets` in `@iec`). `@customer` keeps only the icons no other project has (`packages/customer/…` in `CustomerAssets`) and loads the rest from the main app's paths. Without it they crash inside the main app.
- An icon that two projects draw is kept once, in `@main` under `assets/icons/shared/`, and named in `SharedIcons` (`lib/core/constants/shared_icons.dart`). A module loads it from there without a `package:`; it does not keep its own copy. The same drawing in another colour is not a new file: tint it in code (`SharedIcons.tint`). In a list that mixes shared and module icons, `SharedIcons.packageOf` gives the package.

## 9. Checklist before a screen is done

- [ ] The order matches its page type
- [ ] Built from the shared widgets, with no colour codes typed in the screen
- [ ] The status has the same colour in the list and the detail
- [ ] Loading, empty, error and offline all shown
- [ ] No overflow at 320, 390 and 1024 wide
- [ ] English, Hindi and Gujarati all fit
- [ ] Old keys, callbacks and logic kept
- [ ] A widget test covers the main action, and the screen was rendered and looked at
- [ ] `dart analyze` clean and no new failing tests
- [ ] `docs/PROJECT_STATUS.md` updated

## 10. Start a new detail screen from this

```dart
return Scaffold(
  backgroundColor: AppColors.backgroundColor,
  body: SafeArea(
    bottom: false,
    child: AppDetailBody(
      header: AppDetailHeader(title: title, subtitle: number),
      actions: AppDetailActionBar(
        children: [
          FilledButton(onPressed: canSave ? onSave : null, child: Text(save)),
        ],
      ),
      children: [
        AppDetailStatusBanner(
          tone: AppDetailTone.pending,
          title: statusText,
          subtitle: date,
        ),
        AppDetailHero(
          icon: Icons.currency_rupee_rounded,
          label: amountLabel,
          value: amount,
        ),
        DetailSection(
          title: detailsTitle,
          child: DetailInfoGrid(entries: [(centreLabel, centreName)]),
        ),
      ],
    ),
  ),
);
```

A screen with no buttons leaves out `actions` and `bottom: false`. Good examples to copy:

- Select and form: `lib/features/transfer_requests/view/create_transfer_request_screen.dart`
- Select: `lib/features/role_switcher/view/role_switcher_screen.dart`
- Long form: `modules/iec_executive/lib/features/register_source/view/iec_register_source_screen.dart`
- Module detail: `modules/pickup_supervisor/lib/core/widgets/module_detail_page.dart`
