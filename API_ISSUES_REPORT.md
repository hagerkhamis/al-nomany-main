# تقرير مشاكل الـ APIs

## Base URL
```
https://noamanycenter.com/Api/
```

---

## المشاكل الرئيسية

### 1. مشكلة Response Format
**المشكلة:** الـ API يرجع `{"code": 0, ...}` بينما التطبيق يتوقع `{"status": 200, ...}`

**الحل المطلوب:** توحيد الـ response format لاستخدام `status` بدلاً من `code`

---

## الـ APIs التي بها مشاكل

### 1. API: All_News (الأخبار)
**Endpoint:** `POST https://noamanycenter.com/Api/All_News`

**Request Body:**
```json
{
  "page": "1",
  "per_page": "100",
  "mem_id": "6259"
}
```

**Headers:**
```
Content-Type: application/x-www-form-urlencoded
Accept: application/json
```

**Response المتوقع:**
```json
{
  "status": 200,
  "message": "تم العثور على نتائج",
  "data": [
    {
      "news_id": "6",
      "news_date": "2025-04-29",
      "news_title_ar": "خبر جديد",
      "details_ar": "ert",
      "main_image": ""
    }
  ]
}
```

**Response الفعلي (من الـ logs):**
```json
{
  "code": 0,
  "message": "تم العثور نتائج",
  "data": [...]
}
```

**المشكلة:**
- يرجع `code: 0` بدلاً من `status: 200`
- أحياناً يفشل بـ timeout بعد 30-60 ثانية

---

### 2. API: All_Offers (العروض)
**Endpoint:** `POST https://noamanycenter.com/Api/All_Offers`

**Request Body:**
```json
{
  "page": "1",
  "per_page": "100",
  "mem_id": "6259"
}
```

**Headers:**
```
Content-Type: application/x-www-form-urlencoded
Accept: application/json
```

**Response المتوقع:**
```json
{
  "status": 200,
  "message": "تم العثور على نتائج",
  "data": [
    {
      "offer_id": "...",
      "offer_title": "...",
      ...
    }
  ]
}
```

**Response الفعلي:**
```json
{
  "code": 0,
  "message": "...",
  "data": [...]
}
```

**المشكلة:**
- يرجع `code: 0` بدلاً من `status: 200`
- أحياناً يفشل بـ timeout

---

### 3. API: getAppinfo (معلومات التطبيق)
**Endpoint:** `GET https://noamanycenter.com/Api/getAppinfo`

**Request Body:** لا يوجد (GET request)

**Headers:**
```
Content-Type: application/x-www-form-urlencoded
Accept: application/json
```

**Response المتوقع:**
```json
{
  "status": 200,
  "message": "لقد تم العثور علي نتائج",
  "data": [
    {
      "app_name": "تطبيق انا نعماني",
      "about_app": "...",
      ...
    }
  ]
}
```

**Response الفعلي (من الـ logs):**
```json
{
  "code": 0,
  "message": "لقد تم العثور علي نتائج",
  "data": [...]
}
```

**المشكلة:**
- يرجع `code: 0` بدلاً من `status: 200`
- أحياناً يفشل بـ timeout

---

### 4. API: login_app (تسجيل الدخول)
**Endpoint:** `POST https://noamanycenter.com/Api/login_app`

**Request Body:**
```json
{
  "phone": "01062127599",
  "user_pass": "01062127599"
}
```

**Headers:**
```
Content-Type: application/x-www-form-urlencoded
Accept: application/json
```

**Response المتوقع:**
```json
{
  "status": 200,
  "message": "تم التسجيل بنجاح",
  "data": {
    "mem_id": "6259",
    "name": "ندا حازم سبيكة",
    "m_code": "B868",
    "gender": "F",
    "phone": "01062127599",
    "image": "81b4a3edd1123cf541fba1d111b1cced.png",
    "blocked": "no",
    "branch_id_fk": "5",
    "active": "yes",
    "barcode_img": "barcode_B868.png",
    "branch_name": "الجلاء",
    "img_path": "https://noamanycenter.com/uploads/member/81b4a3edd1123cf541fba1d111b1cced.png",
    "barcode_path": "https://noamanycenter.com/uploads/barcodes/barcode_B868.png"
  }
}
```

**Response الفعلي (من الـ logs):**
```json
{
  "code": 0,
  "message": "تم التسجيل بنجاح",
  "data": {
    "mem_id": "6259",
    "name": "ندا حازم سبيكة",
    ...
  }
}
```

**المشكلة:**
- يرجع `code: 0` بدلاً من `status: 200`
- أحياناً يفشل بـ timeout

---

### 5. API: getProfile (الملف الشخصي)
**Endpoint:** `POST https://noamanycenter.com/Api/getProfile`

**Request Body:**
```json
{
  "mem_id": "6259"
}
```

**Headers:**
```
Content-Type: application/x-www-form-urlencoded
Accept: application/json
```

**المشكلة:**
- يفشل بـ timeout بعد 30-60 ثانية

---

### 6. API: InboxMessages (الرسائل الواردة)
**Endpoint:** `POST https://noamanycenter.com/Api/InboxMessages`

**المشكلة:**
- يفشل بـ timeout بعد 30-60 ثانية

---

## ملخص المشاكل

### 1. Response Format غير متسق
- جميع الـ APIs ترجع `{"code": 0, ...}` بدلاً من `{"status": 200, ...}`
- التطبيق يتوقع `status` وليس `code`

### 2. Timeout Issues
- الـ APIs التالية تفشل بـ timeout:
  - `All_News`
  - `All_Offers`
  - `getProfile`
  - `InboxMessages`
  - `getAppinfo`

### 3. Response Structure
- بعض الـ APIs ترجع `data` كـ List والبعض الآخر كـ Object
- يرجى توحيد البنية

---

## الحلول المطلوبة

### 1. توحيد Response Format
يرجى تغيير جميع الـ APIs لترجع:
```json
{
  "status": 200,  // بدلاً من "code": 0
  "message": "...",
  "data": [...]
}
```

### 2. تحسين الأداء
- تحسين أداء الخادم لتقليل الـ timeout
- أو زيادة الـ timeout في الباك إند

### 3. توحيد Response Structure
- جعل `data` دائماً List حتى لو كان عنصر واحد

### 4. رسائل الخطأ
- إرجاع رسائل خطأ واضحة بالعربية في حالة الفشل

---

## أمثلة على الـ Responses الصحيحة

### Success Response:
```json
{
  "status": 200,
  "message": "تم العثور على نتائج",
  "data": [
    {
      "id": "1",
      "title": "...",
      ...
    }
  ]
}
```

### Error Response:
```json
{
  "status": 400,
  "message": "حدث خطأ في تحميل البيانات",
  "data": null
}
```

---

## ملاحظات إضافية

- جميع الـ APIs تستخدم `Content-Type: application/x-www-form-urlencoded`
- الـ Base URL: `https://noamanycenter.com/Api/`
- الـ timeout الحالي في التطبيق: 60 ثانية

