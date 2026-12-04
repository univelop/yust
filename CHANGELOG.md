## 3.36.2 - 2026-12-04

- Add `getAuthProviderIds` to the auth service
- Validate collection names segment by segment and also check the path of list queries (`getListChunked`, `getDocumentIdsChunked`, `deleteDocsAsBatch`)
- Fix `getDocumentIdsChunked` throwing a `TypeError` in the Dart service

## 3.36.1 - 2026-11-17

- Bump `cloud_firestore` to 6.10.2 and `firebase_core` to 4.15.2 (Firestore security patch for the compromised eMudhra certificates)
- Reject invalid document ids and collection names with `YustInvalidPathSegmentException`

## 3.36.0 - 2026-10-06

- Add `downloadFileOrThrow` to the file service: returns the bytes or throws `YustNotFoundException` for a missing file, instead of `downloadFile`'s empty `Uint8List`
- Add `copyFile` to the file service, copying a file to a new name in the same folder
- Add `YustFile.hasName` and `YustFile.hasStorageLocation`
- `YustFile.toLocalJson` now only requires `name`, so queued downloads and deletes can be cached too; `hash` is round-tripped
- Set the Firestore cache size to unlimited on Flutter, so offline data is no longer evicted past 100 MB
- Support `delete` and `removeFromArray` field transforms in the mocked database service

Breaking changes:

- Remove `YustFile.linkedDocStoresFilesAsMap`, obsolete since the map-based file structure migration completed

## 3.35.3 - 2026-10-23

- Use the provider's given/family name claims (e.g. Microsoft `givenName`/`surname`, OIDC `given_name`/`family_name`) when creating a `YustUser` after an OAuth sign-in, instead of splitting `displayName`

## 3.35.2 - 2026-09-29

- Fixes for file handling

## 3.35.1 - 2026-09-29

- Add `YustFile.virusScanResult` (`YustFileScan`: `status`, `signature`, `reason`, `scannedAt`), written by the backend; clients only write `YustFileScan.pending()` on creation
- Add `YustFile.isScannedClean` / `isScannedInfected`. No verdict means not scanned, not safe; unknown statuses read as `error`
- Add `Yust.helpers.dateTimeFromJson` for dates arriving as `DateTime` or ISO 8601 string

## 3.35.0 - 2026-09-08

- Raise the file size limit to 500 MB and enforce it in one place. `YustFile.maxSizeInBytes` is the new hard ceiling for every upload and download; `downloadFile`'s `maxSize` default rises from 20 MB to it, and `uploadFile`/`uploadStream` now reject anything larger via `Yust.helpers.validateFileSize`. Callers may still apply a stricter limit of their own.
- `downloadFile` throws `YustFileTooLargeException` instead of silently truncating. Previously a file larger than `maxSize` came back as a partial buffer that looked like a valid file, which corrupted anything that round-tripped it - renaming a file and duplicating a record both re-upload what they download.

## 3.34.0 - 2026-09-07

- Normalize user emails to trimmed lowercase everywhere: the `YustUser.email` setter and constructor, `createAccount`, `changeEmail`, `sendPasswordResetEmail`, `addUserNamePasswordToAccount`, and the email-based lookups when linking or provisioning a `YustUser` after an OAuth/OpenID sign-in. Firestore compares strings case-sensitively, so emails delivered in mixed case by identity providers previously created users that could not be found by email. Use `YustUser.normalizeEmail` for your own email lookups.
- Add `completeSignInWithRedirect` to the auth service. On web, OAuth sign-in with `redirect: true` reloads the page on return from the provider, discarding the in-flight `signInWith...` call before it can provision a `YustUser` — leaving an authenticated Firebase user with no matching `YustUser`. Call `completeSignInWithRedirect` once at app startup to fetch the pending redirect result and create/link the `YustUser`. No-op when there is no pending redirect (safe to call on every startup) and on non-web platforms.

## 3.33.5 - 2026-08-25

- Force Firestore XHR long-polling on WebKit browsers (Safari on macOS, all iOS browsers) to work around severe read/listener stalls in Safari >= 26.4 (firebase/firebase-js-sdk#9789)
- Drop update mask paths that are missing from the saved data, so partial updates no longer fail on stale field paths
- Narrow the `googleapis_auth` import in `YustAuthService` (dart) to `ServiceAccountCredentials`, resolving the `RSAPrivateKey` ambiguity with `dart_jsonwebtoken` on `googleapis_auth` >= 2.1.0

## 3.33.4 - 2026-07-28

- Add `favorite` flag to `YustFile` and `YustImage`

## 3.33.3 - 2026-07-23

- Fix document ID ordering in the mocked database service
- Fix OAuth sign-in on iOS and Android when using a custom auth domain

## 3.33.2 - 2026-05-18

- Fix handling of empty maps in `YustDatabaseService` (dart-only)

## 3.33.1 - 2026-05-15

- Support PITR in mocked database service

## 3.33.0 - 2026-05-04

- Add optional `userAgent` to `Yust.initialize` so backend traffic is easier to spot in logs
- Fix reading file-related values on `YustImage`

## 3.32.1 - 2026-04-04

- Fix flutter & dart interface compatibility

## 3.32.0 - 2026-04-04

- Add optional `credentials` parameter to `Yust.initialize` to allow passing in-memory service account credentials instead of reading from a file

## 3.31.4 - 2026-03-21

- Add optional `backendAuthId` to `Yust.initialize` so server-side Dart can obtain a Firebase ID token via `getJWTToken` (custom token exchange) instead of throwing `UnsupportedError`
- Add optional `targetUrl` to `getJWTToken` and `getAuthTokenForAuthId` to embed a `resource` custom claim for URL-scoped tokens (validated by API middleware)

## 3.31.3 - 2026-03-16

- Trim long push notifications to avoid send failures
- In transform operations, remove invalid documents when the id field is not given instead of failing

## 3.31.2 - 2026-02-18

- Add optional `scopes` parameter to `signInWithOpenId` for OpenID Connect (OAuth provider scopes)

## 3.31.1 - 2026-02-16

- Fix file name missing in URL

## 3.31.0 - 2026-02-04

- Add file access service and signed URL helpers for image/file previews
- Add path, thumbnails and `createThumbnail` to YustFile/YustImage; add `copyWith` to file model
- Fix YustFile.fromJson implementation

## 3.30.0 - 2025-12-19

- Add supported for map based file structure

## 3.29.8 - 2025-12-08

- Fix for pagination with corrupted documents

## 3.29.7 - 2025-11-28

- Fix for mime package version conflict

## 3.29.6 - 2025-10-01

- Implement update mask support for YustUser
- Refactor deleteAll to delete via IDs for better performance
- Set content disposition by default for uploaded files
- Add new functions to edit file metadata and update content disposition
- Remove deprecated onSave and onDelete callbacks from YustDoc

## 3.29.5 - 2025-09-17

- Fix for file service functions

## 3.29.4 - 2025-09-03

- Fixes for mocked database service

## 3.29.3 - 2025-08-29

- Add bucketname parameter to all file service functions
- Add ability to add custom metadata to files
- Refactor file service interfaces and implementations
- Improve file exists functionality in Flutter service

## 3.29.2 - 2025-08-25

- Fix for doNotCreate and updateMask

## 3.29.1 - 2025-08-21

- Add redirect parameter to auth service methods

## 3.29.0 - 2025-08-20

- Upgrade Flutter version to 3.32
- Add collection group support to database service for cross-collection queries
- Upgrade package versions and remove deprecated dependencies

## 3.28.6 - 2025-08-25

- Fix for doNotCreate and updateMask

## 3.28.5 - 2025-08-19

- Add `includeNumber` property to YustAddress for better address display control
- Refactor datetime handling and add new datetime helper functions
- Add email verification functions to YustAuthService (isEmailVerified, sendEmailVerification, reloadCurrentUser)
- Update display name during user creation
- Add minute granularity flag for datetime operations
- Fix YustDatabaseService Flutter ignoring updateMask when doNotCreate is true

## 3.28.4 - 2025-08-11

- Fix `startAfterDocument` in YustDatabaseService

## 3.28.3 - 2025-08-08

- Fix `isIso8601String` extension

## 3.28.2 - 2025-08-06

- Improve Number Formatting
- Improve Mocked DB Service
- Improve Date Checking

## 3.28.1 - 2025-07-14

- Add support for Time-To-Live (via expireAt) in YustDoc

## 3.28.0 - 2025-07-08

- Improve randomString method
- Update dependencies

## 3.27.8 - 2025-05-30

- Fallback for too long update masks

## 3.27.7 - 2025-04-30

- Fix getListChunked with unequal filters

## 3.27.6 - 2024-04-24

- Fix for DateTime Regex

## 3.27.5 - 2024-04-07

- Improvements for YustFileService

## 3.27.4 - 2024-03-28

- Improvements for Location Handling
- Improvements for File Handling

## 3.27.3 - 2024-03-26

- Add `addUserNamePasswordToAccount` Method to `YustAuthService`

## 3.27.2 - 2024-03-21

- Fix for PushNotificationService Flutter Interface

## 3.27.1 - 2024-03-21

- Add new Yust Push Notification Service

## 3.27.0 - 2024-03-04

- Add YustImage Class
- Add createdAt for YustFiles

## 3.26.10 - 2024-02-24

- Fixes for YustDatabaseServiceMocked

## 3.26.9 - 2024-02-21

- Improved YustFilterComparator

## 3.26.8 - 2024-02-11

- Fix for getAuthStateStream

## 3.26.7 - 2024-02-11

- Improvements for YustAuthService

## 3.26.6 - 2024-02-03

- Improvements for YustFileService

## 3.26.5 - 2024-01-31

- Fixes for AuthService Mocked

## 3.26.4 - 2024-01-31

- Improved AuthService & AuthService Mocked

## 3.26.3 - 2024-01-21

- Getting ready for flutter version upgrade

## 3.26.2 - 2024-01-20

- Fix for AuthService login with Apple

## 3.26.1 - 2024-01-13

- Improve YustFile

## 3.26.0 - 2024-12-16

- Fixes for YustDatabaseServiceMocked
- Version Bump

## 3.25.6 - 2024-12-13

- Fixes

## 3.25.5 - 2024-11-01

- Fix for YustFileServiceDart
- Activate cSpell

## 3.25.4 - 2024-10-29

- Fix for YustFileServiceDart

## 3.25.3 - 2024-10-28

- Improved YustDatabase Statistics

## 3.25.2 - 2024-10-25

- Fixes for YustDatabaseServiceMocked

## 3.25.1 - 2024-10-25

- Database service fixes
- Better retry logic

## 3.25.0 - 2024-10-14

- Database service fixes

## 3.24.5 - 2024-09-14

- Geo-Location improvements
- Database service fixes

## 3.24.4 - 2024-08-16

- User Authorization Improvements

## 3.24.3 - 2024-08-15

- Bump Version

## 3.24.2 - 2024-08-15

- Further Fixes for YustDatabaseService Filters

## 3.24.1 - 2024-08-12

- Fixes for YustDatabaseService Filters

## 3.24.0 - 2024-07-29

- Bump Version

## 3.23.6 - 2024-07-18

- Add support for PITR in YustDatabaseService

## 3.23.5 - 2024-07-16

- Improvement to YustDatabaseService

## 3.23.4 - 2024-07-11

- Fixes for mocked file service

## 3.23.3 - 2024-07-10

- Add mocked file service

## 3.23.2 - 2024-07-01

- Fix download URL

## 3.23.1 - 2024-06-27

- Improve String Extension

## 3.23.0 - 2024-06-11

- Realign YustUI & Yust-Version

## 3.22.1 - 2024-06-07

- Improvements to YustFileService

## 3.21.2 - 2024-06-07

- Fixes & improvements for YustDatabaseService

## 3.22.0 - 2024-05-30

- Make yust ready for Flutter 3.22.1

## 3.21.1 - 2024-05-15

- Support DB Statistics in mocked DB Service

## 3.21.0 - 2024-05-14

- Upgrade dependencies

## 3.20.5 - 2024-04-28

- Fix filter bug

## 3.20.4 - 2024-04-19

- Improve Database Statistics
- Fix orderBy bug

## 3.20.2 - 2024-04-18

- Added lastLoginDomain field to YustUser

## 3.20.0 - 2024-04-14

- Improve file picker

## 3.19.6 - 2024-04-06

- Further improved getListChunked sorting

## 3.19.5 - 2024-04-03

- Improved Error Handling for Database Service

## 3.19.4 - 2024-04-03

- Fix get list chunked sorting

## 3.19.3 - 2024-04-02

- Fix get list chunked

## 3.19.2 - 2024-04-01

- Upgrade Flutter

## 3.19.1 - 2024-03-19

- Fix bugs

## 3.19.0 - 2024-03-15

- Move YustDatabaseService to the Yust instance, instead of being static
- Add support for DB Action Statistics
- Fix bugs

## 3.18.1 - 2024-03-06

- add ServerNow

## 3.18.0 - 2024-02-17

- Add multi language support
- Fix bugs

## 3.17.3 - 2024-02-09

- Fix bugs

## 3.17.2 - 2024-01-22

- Fix bugs

## 3.17.1 - 2024-01-22

- Fix bugs

## 3.17.0 - 2024-01-21

- Add sum and average to datebase service
- Fix bugs

## 3.16.1 - 2024-01-01

- Disable persistence for web

## 3.16.0 - 2023-12-18

- Profile picture for user
- Improve transactions
- Add batches
- Fix bugs

## 3.15.1 - 2023-12-05

- Update Google APIs

## 3.15.0 - 2023-11-17

- Improve Yust Select
- Add Google Cloud helpers
- Improve date calculation
- Fix bugs

## 3.14.0 - 2023-10-06

- Fix bugs

## 3.13.0 - 2023-09-12

- Small improvements

## 3.12.2 - 2023-08-27

- Implement getListChunked for Flutter

## 3.12.1 - 2023-08-24

- Fix bugs

## 3.12.0 - 2023-08-20

- Upgrade to Flutter 3.10
- Add Apple Login

## 3.11.2 - 2023-07-28

- Improve database service error handling

## 3.11.1 - 2023-07-18

- Improve file service

## 3.11.0 - 2023-07-16

- Add count to database service
- Implement file service for server

## 3.10.0 - 2023-06-17

- Add not null filter

## 3.9.0 - 2023-05-14

- Small improvements

## 3.8.5 - 2023-05-02

- Improve authentication

## 3.8.4 - 2023-05-01

- Improve authentication

## 3.8.3 - 2023-04-21

- Fix greater filters

## 3.8.2 - 2023-04-20

- Fix bugs

## 3.8.1 - 2023-04-16

- Fix bugs

## 3.8.0 - 2023-04-16

- Add user auth id
- Upgrade firebase packages
- Fix bugs

## 3.7.0 - 2023-03-27

- Improve datetime handling
- Fix bugs

## 3.6.1 - 2023-02-27

- Little improvements
- Fix bugs

## 3.6.0 - 2023-02-19

- Add OAuth authentication
- Add update mask to YustDoc
- Add YustSnapshot
- Update firebase packages
- Improvements
- Fix bugs

## 3.5.0 - 2023-01-16

- Improve mocked database service
- Fix bugs

## 3.4.0 - 2022-12-16

- Add getDocsChunked
- Add modifiedAt to YustFile
- Round doubles
- Improve filters
- Fix bugs

## 3.3.2 - 2022-11-22

- Fix bugs

## 3.3.1 - 2022-11-15

- Improve date time handling
- Add do not create option to save doc

## 3.3.0 - 2022-11-13

- Add update masks
- Add hasAuthor and hasOwner to doc setup
- Improve notifications
- Remove forUser filter
- Improve dart database service

## 3.2.0 - 2022-10-09

- Add mock database
- Improve database service
- Fix bugs

## 3.1.0 - 2022-08-28

- Add file service.
- Fix bugs

## 3.0.0 - 2022-07-30

- Refactoring, move UI components to new package yust_ui.
- Fix bugs

## 3.0.0-dev.12 - 2022-07-14

- Fix bugs

## 3.0.0-dev.11 - 2022-07-03

- Fix bugs

## 3.0.0-dev.10 - 2022-06-12

- Fix bugs

## 3.0.0-dev.9 - 2022-06-11

- Add dropzone to file picker
- Upgrade to Flutter 3
- Improve image caching
- Fix bugs

## 3.0.0-dev.8 - 2022-05-12

- Fix bugs

## 3.0.0-dev.7 - 2022-05-01

- Add yust filter
- Add offline compatibility for image and file picker.
- Improve notifications
- Add hash to files
- Fix bugs

## 3.0.0-dev.6 - 2022-04-02

- Track last user login time
- Fix bugs

## 3.0.0-dev.5 - 2022-03-07

- Fix iOS App initialization

## 3.0.0-dev.4 - 2022-03-05

- Fix iOS App initialization

## 3.0.0-dev.3 - 2022-03-04

- Textfield validation
- Traversal object helper
- Remove yust store
- Improve state management
- Rework json logic

## 3.0.0-dev.2 - 2022-02-17

- Scrollbars for web
- Descriptions for alerts
- Unit test support
- Improve read only mode
- Improve timestamp handling
- Fix bugs

## 3.0.0-dev.1 - 2022-01-08

- New widget layout
- Add pagination for lists
- Download images
- Improve routing
- Fix bugs

## 2.6.1 - 2021-11-29

- Fix bugs

## 2.6.0 - 2021-11-28

- Improve text field
- Improve firebase emulators
- Fix bugs

## 2.5.3 - 2021-10-23

- Add validator to text field dialog
- Improve date and time picker
- Support firebase emulator
- Improve image picker and galery

## 2.5.2 - 2021-10-02

- Add multiple image support to image picker

## 2.5.1 - 2021-10-01

- Optimize widgets for smaller screens

## 2.5.0 - 2021-10-01

- Migrate to Flutter 2.5.1
- Improve text and number fields
- Improve image picker
- Disable persistence for browser
- Fix bugs

## 2.4.0 - 2021-08-27

- Add validation to input fields
- Add controllers to input fields
- Fix bugs

## 2.3.0 - 2021-08-07

- Improve focus handling
- Improve timestamp convertion
- Fix bugs

## 2.2.0 - 2021-07-02

- Add checkbox control for switch
- Support Firebase subcollections
- Add quality setting to image picker
- Improve file offline handling

## 2.1.1 - 2021-06-03

- Improve null safety

## 2.1.0 - 2021-05-30

- Improve text dialog
- Improve file opening
- Improve null safety

## 2.0.0 - 2021-05-18

- Add null safety

## 1.9.3 - 2021-05-03

- Add read only to widgets
- Change time picker input hint
- Add pop up title to time picker

## 1.9.2 - 2021-04-12

- Improve number field

## 1.9.1 - 2021-04-11

- Upgrade firebase packages
- Add YustSerializable for a bette toJson support

## 1.9.0 - 2021-04-01

- Upgrade to Flutter 2
- Add time picker keyboard support

## 1.8.4 - 2021-03-27

- Fix bilding issue

## 1.8.3 - 2021-03-26

- Improve mapToJson support
- Remove web helper
- Fix flutter web support

## 1.8.2 - 2021-03-09

- Fix file exists

## 1.8.1 - 2021-03-08

- Fix file upload

## 1.8.0 - 2021-03-07

- Add button tile
- Add prefix icon to text and number field

## 1.7.0 - 2021-02-26

- Update firebase
- Support flutter web directly

## 1.6.1 - 2021-02-22

- Improve mapToJson

## 1.6.0 - 2021-02-19

- Improve date time handling
- Add offline check
- Improve yust doc

Breaking changes:

- `YustDoc.mapFromJson` returs DateTime values instead of Timestamp values.
- Therefore `YustDoc.mapToJson` transfers DateTime values to Timestamps.

## 1.5.0 - 2021-02-19

- Add time picker
- Add input tile
- Migrate to Flutter 1.12
- Improve reset password
- Improve image picker
- Improve resize image
- Improve text field
- Improve map from json
- Improve modal buttons
- Usability improvements
- Fix bugs

## 1.4.0 - 2020-11-14

- Add image handling for web
- Add multiple image picking
- Add file picker
- Improve authentication
- Add file download
- Add file exisit check
- Fix bugs

## 1.3.0 - 2020-09-24

- Update firebase
- Add image picker
- Improve number field

## 1.2.2 - 2020-09-11

- Fix widget overflows

## 1.2.1 - 2020-09-08

- Improve serialization

## 1.2.0 - 2020-09-07

- Add onEditingComplete to widgets
- Improve store builder

## 1.1.0 - 2020-09-01

- Add prefix icon to widgets

## 1.0.1 - 2020-08-20

- Improve switch

## 1.0.0 - 2020-08-01

- Add created by, modified at, modified by
- Improve number field
- Improve authentication
- Improve widgets

## 0.5.0 - 2020-06-05

- Improve authentication
- Improve filtering
- Improve user subscriber
- Support Flutter Web
- Support Firestore timestamps:
  Set `useTimestamps` in `Yust.initialize` to `true`
- Improve JSON Serialization
- Add useful widgets
- Add documentation
- Fix issues

Breaking changes:

- `createdAt` in YustDoc changed type from String to DateTime.
- Use `formatDate` and `formatTime` in YustService if you switch to Firebase timestamps. Use `formatIsoDate` and `formatIsoTime` for the old ISO Datetime format.

## 0.4.0 - 2020-01-17

- Update to Flutter 1.12
- Add insights to doc builder
- Improve date picker
- Improve push notifications
- Enable offline persistance
- Improve sign in and sign up
- Improve routing
- Make user extendable
- Improve descanding ordering

## 0.3.0 - 2019-10-25

- Improve doc builder
- Add sorting for queries
- Add getDocOnce and getDocsOnce queries
- Add switch tile widget
- Add notifications and badges
- Add progress button
- Add account edit screen
- Use firebase document merging
- Improvements and hotfixes

## 0.2.0 - 2019-07-31

- Improve filters
- Add random string generator
- Add account screen
- Improvements and hotfixes

## 0.1.0 - 2019-07-23

- Initial release
- Firebase Authentication
- Firestore load and save services
- Widgets to handle firebase requests
