# Firebase Index Setup Required

## Problem
The emergency alert broadcasting system requires a Firestore composite index to work properly.

## Error Message
```
The query requires an index. You can create it here:
https://console.firebase.google.com/v1/r/project/lifeline-51866/firestore/indexes?create_composite=Ck9wcm9qZWN0cy9saWZlbGluZS01MTg2Ni9kYXRhYmFzZXMvKGRlZmF1bHQpL2NvbGxlY3Rpb25Hcm91cHMvcmVxdWVzdHMvaW5kZXhlcy9fEAEaCgoGc3RhdHVzEAEaDgoKY3JlYXRlZF9hdBACGgwKCF9fbmFtZV9fEAI
```

## Solution: Create the Index

### Option 1: Auto-Create via Link (RECOMMENDED)
Click this link to automatically create the required index:
https://console.firebase.google.com/v1/r/project/lifeline-51866/firestore/indexes?create_composite=Ck9wcm9qZWN0cy9saWZlbGluZS01MTg2Ni9kYXRhYmFzZXMvKGRlZmF1bHQpL2NvbGxlY3Rpb25Hcm91cHMvcmVxdWVzdHMvaW5kZXhlcy9fEAEaCgoGc3RhdHVzEAEaDgoKY3JlYXRlZF9hdBACGgwKCF9fbmFtZV9fEAI

### Option 2: Manual Index Creation
1. Go to Firebase Console: https://console.firebase.google.com/
2. Select project: **lifeline-51866**
3. Navigate to: **Firestore Database** → **Indexes**
4. Click **Add Index** (or "Create Index")
5. Configure:
   - **Collection ID:** `requests`
   - **Fields:**
     - Field 1: `status` → Ascending
     - Field 2: `created_at` → Descending
6. Click **Create**

### Option 3: Deploy via Firestore Indexes File
Create or update `firestore.indexes.json`:

```json
{
  "indexes": [
    {
      "collectionGroup": "requests",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "status",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "created_at",
          "order": "DESCENDING"
        }
      ]
    }
  ]
}
```

Then deploy:
```bash
firebase deploy --only firestore:indexes
```

## Why This Is Needed
Firestore requires composite indexes for queries that:
1. Filter on one field (`status == 'active'`)
2. Sort on another field (`orderBy('created_at', descending: true)`)

Without this index, Firestore cannot efficiently execute the query and rejects it.

## Timeline
- Index creation takes **1-5 minutes** to build
- You'll see status: "Building" → "Enabled"
- Once enabled, hot reload the app and emergency alerts will work

## Note
The **messaging fix** I just applied (correcting request IDs) is separate from this index issue. Both need to be working for the complete blood donation flow:
1. ✅ Messaging fix applied (restart app to test)
2. ⏳ Index needs to be created (follow steps above)
