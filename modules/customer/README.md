# customer

Child module of `eerl_app` for the outbound **Customer** role: the person at a
pickup point (the docs call it the Source, role key `SOURCE`). The host opens
`CustomerDashboardShell` on `/customer` and supplies logout; theme, text
styles, colours, the Manrope font, the shared dashboard widgets and every icon
come from `eerl_app`.

Layout: `lib/features/<feature>/{model,data,view,widgets}`, strings in
`lib/l10n/customer_{en,gu,hi}.arb` (`flutter gen-l10n` in this folder).
`assets/icons/` holds only the icons no other project has; an icon another
project also draws is loaded from the main app (`CustomerAssets`,
`SharedIcons`).

Built from Figma (file "EERL", page "Design - Outbound"): Home, My collection
and Share (CS-M01), Extra pickup (CS-M02), Change schedule, Pause pickups and
Complaint or feedback, Recommend a business (CS-M03) (Change schedule and Pause
pickups each have their own row on Home, with no chooser between), My pickups, the pickup
record and Report a mistake (CS-M05), Notifications, Profile, My pickup point
and My requests (CS-M04). There is no bottom bar: Home, with
every other screen pushed over it. Address and location shows a Google map
(`CustomerPinMap`; tests swap it through `CustomerPinMap.mapBuilder`). Not
built yet: the Customer login.

The screens are static for now: they read `CustomerHomeMockData`. Inside the
app (`live: true`) Home shows the new user's state, never the sample data, and
a form that asks for something (extra pickup, schedule change, pause,
complaint, recommendation) says Coming Soon until the host passes its save callback, so
nothing is reported as sent that was not saved.

The database belongs to `@main`: this module gets no SQL of its own. Tests
are in the root `test/features/customer/`.
