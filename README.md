# TaxMate Complete Flutter App (All 8 Screens)

Includes all UI screens wired together with interactive dummy state:
1. `lib/screens/login_screen.dart` — Welcome back (Log in)
2. `lib/screens/set_new_password_screen.dart` — Set new password
3. `lib/screens/home_screen.dart` — Main shell with Home dashboard + Bottom Navigation
4. `lib/screens/my_documents_screen.dart` — My Documents (Upload box, Document type, Assessment year, Uploaded files)
5. `lib/screens/choose_document_screen.dart` — Choose Document (Select a file, Selected file preview, Continue/Cancel)
6. `lib/screens/upload_complete_screen.dart` — Upload Complete confirmation screen
7. `lib/screens/my_profile_screen.dart` — My Profile (Avatar initials, Taxpayer account badge, Personal details, Edit Profile)
8. `lib/screens/edit_profile_screen.dart` — Edit Profile (Editable personal details, Save Changes/Cancel)

## Setup in VS Code

```bash
flutter create . --project-name taxmate
flutter pub get
code .
flutter run
```
