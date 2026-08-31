# TODO - Profile/Logout, Remove OTP, DB-backed Auth (Supabase), Fix Care Calendar

- [ ] Create Profile option in bottom navigation (update AppShell) and add ProfileScreen.
- [ ] Wire logout button to authProvider.notifier.logout() and navigate to login.
- [ ] Remove OTP card from DashboardScreen.
- [ ] Remove/hide OTP flow from ChangePasswordScreen and optionally remove OTP routes/screens.
- [ ] Replace AuthRepositoryImpl mock auth with Supabase Auth integration (option A).
- [ ] Update auth flow to persist user session (tokens/user json) as needed.
- [ ] Fix GardenCalendarScreen layout errors (GridView + ListView nesting, invalid widget sizes/constraints).
- [ ] Run `flutter analyze` and fix any compile/runtime issues.

