# Plan — Collaborative Kanban Boards

A kanban board app for organizing work with boards, columns and cards, shared with your team via invite codes. Runs on **web, Android, and iOS** from a single Flutter codebase. The backend is **Firebase** (Authentication + Cloud Firestore), so anyone who clones this repo gets their own independent instance with their own data.

Same visual family and deployment process as [Share](https://github.com/ficiverson/share).

---

## 1. Prerequisites

| Tool | Minimum version | Download |
|---|---|---|
| Flutter SDK | 3.22+ | https://docs.flutter.dev/get-started/install |
| Node.js | 18+ | https://nodejs.org |
| Firebase CLI | latest | `npm install -g firebase-tools` |
| FlutterFire CLI | latest | `dart pub global activate flutterfire_cli` |
| Git | any | https://git-scm.com |

Verify: `flutter doctor`

## 2. Create the Firebase project

1. Go to [console.firebase.google.com](https://console.firebase.google.com) → **Add project**.
2. **Build → Authentication → Get started** → enable **Email/Password**.
3. **Build → Firestore Database → Create database** → production mode, region near you.
4. **Build → Hosting → Get started** (web only).

## 3. Clone and set up

```bash
git clone https://github.com/ficiverson/plan.git
cd plan
flutter create . --platforms=web,android,ios
flutter pub get
```

## 4. Connect Firebase to Flutter

```bash
firebase login
flutterfire configure
```

Select YOUR project; this regenerates `lib/firebase_options.dart` pointing at your own instance.

## 5. Firestore security rules

Apply in **Firebase Console → Firestore → Rules** so only board members can access their data:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /boards/{boardId} {
      allow create: if request.auth != null
        && request.auth.uid in request.resource.data.memberUids;
      allow read, update: if request.auth != null
        && (request.auth.uid in resource.data.memberUids
            // joining by invite code: only allowed to add yourself
            || request.resource.data.memberUids.hasAll(resource.data.memberUids)
               && request.resource.data.memberUids.removeAll(resource.data.memberUids)
                  == [request.auth.uid].toSet());
      allow delete: if request.auth != null
        && request.auth.uid == resource.data.ownerUid;

      match /{sub=**} {
        allow read, write: if request.auth != null
          && request.auth.uid in get(/databases/$(database)/documents/boards/$(boardId)).data.memberUids;
      }
    }
  }
}
```

> Note: joining by code requires listing boards by `code`. If you prefer stricter rules, move the join into a Cloud Function.

## 6. Run locally

```bash
flutter run -d chrome
```

## 7. Deploy to web (Firebase Hosting)

```bash
flutter build web --release
firebase use --add   # pick your project, alias "default"
firebase deploy --only hosting
```

Your instance is live at `https://<your-project-id>.web.app`.

## 8. Data model

- `boards/{boardId}` — name, invite `code`, `ownerUid`, `memberUids[]`, `createdAt`
- `boards/{boardId}/columns/{columnId}` — name, order
- `boards/{boardId}/cards/{cardId}` — title, description, columnId, order, labelColorIndex, createdBy, createdAt

## Disclaimer

Independent open-source project inspired by popular kanban tools. Not affiliated with, endorsed by, or connected to any of them.
