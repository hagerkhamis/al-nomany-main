# تقرير مشكلة الـ Timeout

## ⚠️ تحديث مهم
**الباك إند أكد أن جميع الـ APIs تعمل بشكل صحيح في Postman:**
- `getAppinfo`: ✅ 200 OK (533 ms)
- `getProfile`: ✅ 200 OK (569 ms)
- `InboxMessages`: ✅ 200 OK (551 ms)
- `All_News`: ✅ 200 OK (571 ms)
- `All_sliders`: ✅ 200 OK (527 ms)
- `All_Offers`: ✅ 200 OK (1.29 s)

**الخلاصة:** المشكلة **ليست في الباك إند**، بل في **التطبيق** نفسه.

## المشكلة
جميع الـ APIs تفشل بـ **connection timeout** بعد **60 ثانية** (0:01:00.000000) في التطبيق، بينما تعمل بشكل صحيح في Postman.

## الدالة التي فيها المشكلة

**الملف:** `lib/core/utils/network/network_utils.dart`

**الدالة:** `DioUtils._internal()` (Constructor)

**الكود:**

```dart
DioUtils._internal() {
  _options = BaseOptions(
    baseUrl: Api.baseUrl,
    connectTimeout: const Duration(milliseconds: 60000), // 60 seconds
    
    ///The interval between receiving data before and after the response stream
    receiveTimeout: const Duration(milliseconds: 60000), // 60 seconds
    
    ///Send timeout
    sendTimeout: const Duration(milliseconds: 60000), // 60 seconds

    ///If the returned is json (content-type), dio is automatically converted to json by default, no need to manually transfer
    ///(https://github.com/flutterchina/dio/issues/30)
    responseType: ResponseType.plain,

    //Default headers configuration
    headers: headers,

    validateStatus: (status) {
      //Whether to use http status code for judgment, true means not to use http status code for judgment
      return true;
    },
  );
  _dio = Dio(_options);

  //Add cookie blocker management
  //    _dio.interceptors.add(CookieManager(CookieJar()));

  //Unified request header interceptor
  _dio!.interceptors.add(AuthInterceptor());

  //Web log blocker
  _dio!.interceptors.add(LoggingInterceptor());

  _dio!.interceptors.add(AdapterInterceptor());
}
```

## الـ APIs المتأثرة

جميع الـ APIs التالية تفشل بـ timeout:

1. **All_sliders** (الإعلانات)
2. **All_Offers** (العروض)
3. **All_News** (الأخبار)
4. **InboxMessages** (الرسائل)
5. **getProfile** (الملف الشخصي)
6. **getAppinfo** (معلومات التطبيق)

## رسالة الخطأ

```
DioException [connection timeout]: The request connection took longer than 0:01:00.000000 and it was aborted. 
To get rid of this exception, try raising the RequestOptions.connectTimeout above the duration of 0:01:00.000000 
or improve the response time of the server.
```

## الـ Request Details

**Base URL:** `https://noamanycenter.com/Api/`

**Request Method:** POST (للمعظم) / GET (لبعض الـ APIs)

**Headers:**
```
Accept: application/json
authorization: (empty)
content-type: application/x-www-form-urlencoded
```

**Request Body Example (All_Offers):**
```json
{
  "page": "1",
  "per_page": "100",
  "mem_id": "6259"
}
```

## 🔍 تحليل المشكلة

### المشكلة الحقيقية
- الـ APIs تعمل بشكل صحيح في Postman (في ثوانٍ)
- لكنها تفشل في التطبيق بـ timeout بعد 60 ثانية
- هذا يعني أن **المشكلة في التطبيق** وليس في الباك إند

### الأسباب المحتملة
1. **مشكلة في الـ Emulator/Device:**
   - الـ emulator قد لا يستطيع الوصول إلى الخادم
   - مشكلة في الـ network configuration للـ emulator

2. **مشكلة في الـ Network Configuration:**
   - الـ requests تُرسل لكن لا تصل إلى الخادم
   - مشكلة في الـ DNS resolution
   - مشكلة في الـ SSL/TLS certificates

3. **مشكلة في الـ Interceptors:**
   - أحد الـ interceptors قد يمنع الـ request من الوصول
   - `AdapterInterceptor` قد يسبب مشكلة

4. **مشكلة في الـ Request Format:**
   - الـ request format في التطبيق قد يختلف عن Postman
   - مشكلة في الـ headers أو الـ body encoding

## ملاحظات

- الـ timeout الحالي في التطبيق: **60 ثانية** (60000 milliseconds)
- جميع الـ APIs تفشل بعد **60 ثانية بالضبط**
- الـ requests يتم إرسالها بشكل صحيح (من الـ logs)
- **المشكلة:** الـ requests لا تصل إلى الخادم أو لا تصل بشكل صحيح
- **الباك إند:** جميع الـ APIs تعمل بشكل صحيح في Postman (في ثوانٍ)

## الـ Logs

```
❌❌ Request failed completely for URL: All_sliders
❌❌ Error type: DioException
❌❌ Error details: DioException [connection timeout]: The request connection took longer than 0:01:00.000000 and it was aborted.
❌❌❌ DioException type: DioExceptionType.connectionTimeout
❌❌❌ DioException message: The request connection took longer than 0:01:00.000000 and it was aborted.
❌❌❌ DioException response: null
❌❌❌ DioException status code: null
Time: انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى
```

## ✅ الحلول المقترحة

### 1. فحص الـ Emulator/Device
- جرب على device حقيقي بدلاً من emulator
- تأكد من أن الـ emulator/device متصل بالإنترنت
- جرب على شبكة مختلفة (WiFi vs Mobile Data)

### 2. فحص الـ Network Configuration
- تأكد من أن الـ base URL صحيح: `https://noamanycenter.com/Api/`
- تأكد من أن الـ SSL certificate صحيح
- جرب تعطيل SSL verification مؤقتاً للاختبار

### 3. فحص الـ Interceptors
- تعطيل `AdapterInterceptor` مؤقتاً للاختبار
- فحص الـ logs من `LoggingInterceptor` للتأكد من أن الـ requests تُرسل

### 4. فحص الـ Request Format
- مقارنة الـ request format في التطبيق مع Postman
- التأكد من أن الـ headers و الـ body encoding صحيحين

### 5. زيادة الـ Timeout (حل مؤقت)
- زيادة الـ timeout إلى 120 ثانية للاختبار
- إذا عمل، فالمشكلة في الـ network connection

---

**ملاحظة:** الباك إند أكد أن جميع الـ APIs تعمل بشكل صحيح في Postman. المشكلة في التطبيق نفسه - الـ requests لا تصل إلى الخادم أو لا تصل بشكل صحيح.

