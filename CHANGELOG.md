# Changelog - AR Rahman Foundation App

---

## [2.0.0] - 2025-12-10 (The "Next-Gen" Update) 🚀

> **Major Release:** Complete UI overhaul and core logic restructuring. The app has been upgraded from a basic management tool to a premium fintech-standard application.

### 🔥 UI/UX Transformation
- **Brand New Design Language:** Adopted "Emerald & Gold" premium theme.
- **Bento Grid Dashboard:** Introduced Apple-style dashboard with smart widgets.
- **Glassmorphism & Floating Elements:** Added floating navigation bar and glass-effect cards.
- **Login System:** Implemented a secure, modern entry point for Admins.

### ⚙️ Core Logic Overhaul
- **Smart Balance Engine:** Rewrote `TransactionProvider` to calculate balances directly from live member data (100% Accuracy).
- **Advanced Loan System:** - Dual-Tab Interface (Request vs List).
  - Automated Approval/Rejection workflow.
  - Auto-deduction from balance upon approval.
- **Dynamic Search:** Real-time member searching (Name/Phone) added to Member List.
- **Intelligent Deposit:** Live profile preview and duplicate payment detection during deposits.

### 🐛 Critical Fixes
- Fixed calculation errors in Profit/Expense reporting.
- Resolved 'Parameter Mismatch' crashes in Loan Models.
- Fixed 'File Not Found' routing issues.
- Corrected member resignation logic (Loan clearance automation).

---

## [v1.1.0] - 2025-12-09 (Night Session Updates)
আজকের রাতের সেশনে এই মেজর পরিবর্তনগুলো করা হয়েছে:

### 🚀 New Features (নতুন ফিচার)
1. **Profit Distribution System (লাভ বন্টন):**
   - **Cutoff Date Filter:** লাভ বন্টনের সময় তারিখ সিলেক্ট করার অপশন যোগ করা হয়েছে। পুরোনো প্রজেক্টের লাভ যাতে নতুন মেম্বাররা না পায়, তার জন্য এই ফিল্টার।
   - **Net Profit Logic:** `(Business Profit - Already Distributed)` লজিক ব্যবহার করা হয়েছে যাতে একই লাভ বারবার বন্টন না হয়।

2. **Business & Investment Module (বিনিয়োগ ও ব্যবসা):**
   - **Project Management:** নতুন প্রজেক্ট ইনভেস্টমেন্ট, রানিং স্ট্যাটাস এবং ক্লোজ করার অপশন।
   - **Close Project with Loss Handling:** প্রজেক্ট ক্লোজ করার সময় "Return Amount" এডিট করার সুবিধা (যাতে লস হলে কম টাকা এন্ট্রি দেওয়া যায়)।
   - **Profit Return Entry:** নির্দিষ্ট প্রজেক্ট থেকে লাভ এন্ট্রি দেওয়ার ব্যবস্থা।

3. **Smart Deposit Screen (স্মার্ট জমা):**
   - **Duplicate Check:** একই মাসের সঞ্চয় ভুল করে দুবার নেওয়া আটকানোর ব্যবস্থা (লাল ওয়ার্নিং দেখাবে)।
   - **Active Loan Alert:** লোন পরিশোধের সময় মেম্বার সিলেক্ট করলেই "Remaining Due" (বাকি লোন) দেখাবে। লোন না থাকলে টাকা নেওয়া বন্ধ থাকবে।
   - **Custom Date Picker:** পেছনের তারিখের এন্ট্রি দেওয়ার জন্য ডেট পিকার যোগ করা হয়েছে।

4. **Member Profile Update (মেম্বার প্রোফাইল):**
   - **Dual Info Box:** নামের নিচে সঞ্চয় (Savings) এবং বাকি লোন (Loan Due) পাশাপাশি দুটি বক্সে দেখাবে (কালার কোডসহ)।
   - **Sorting Fix:** ট্রানজেকশন হিস্ট্রি তারিখ অনুযায়ী (নতুন আগে) সাজানো হয়েছে।

5. **Daily Ledger (রোজনামচা):**
   - **All Transactions Screen:** সমিতির শুরু থেকে আজ পর্যন্ত সব লেনদেনের রিপোর্ট দেখার পেজ তৈরি করা হয়েছে।

### 🐛 Bug Fixes (বাগ ফিক্স)
- **Loan Screen Dropdown:** মেম্বার সিলেক্ট করলে নাম না দেখানোর সমস্যা সমাধান করা হয়েছে (Variable State Fix)।
- **Loan Decline Logic:** লোন ডিক্লাইন করলে ডাটা ডিলিট না হয়ে "Rejected" স্ট্যাটাস দেখাবে—এই লজিক ঠিক করা হয়েছে।
- **History "No Data" Error:** ফায়ারবেস ইনডেক্স এরর ফিক্স করা হয়েছে (Client-side sorting দিয়ে)।
- **Input Validation:** নেগেটিভ বা শূন্য অ্যামাউন্ট এন্ট্রি বন্ধ করা হয়েছে।

---

## [v1.0.0] - 2025-12-09 (Evening Build)
### 🎉 Initial Release
- Member Management (Add/List).
- Basic Savings Collection.
- Loan Request & Approval System.
- Dashboard with Total Balance.