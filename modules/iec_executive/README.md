# iec_executive

Child module of `eerl_app` for the outbound **IEC Executive** role. The host
opens `IecDashboardShell` on `/iec-executive` and supplies logout; theme, text
styles, colours, the Manrope font and the shared dashboard widgets come from
`eerl_app`.

Layout: `lib/features/<feature>/{model,data,view,widgets}`, strings in
`lib/l10n/iec_{en,gu,hi}.arb` (`flutter gen-l10n` in this folder), icons in
`assets/icons/`.

The screens are static for now: Home reads `IecHomeMockData`. Preview the
first-day (empty) Home with `--dart-define=IEC_FIRST_DAY=true`.
