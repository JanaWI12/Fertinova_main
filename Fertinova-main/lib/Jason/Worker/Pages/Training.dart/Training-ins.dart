import 'package:flutter/material.dart';

class Training_ins extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // أضفنا Scaffold لضمان ظهور الصفحة بشكل صحيح
      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 50),
            child: Column(
              children: [
                // قللنا المسافة جداً عشان العناوين تبان علطول
                const SizedBox(height: 20),
                Text(
                  "عربي",
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF35424A),
                  ),
                ),
                const SizedBox(height: 5),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "قواعد السلامة العامة    ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          "يجب الالتزام بجميع تعليمات السلامة وارتداء معدات الحماية المطلوبة أثناء العمل في المناطق الخطرة، وعدم تجاهل أي إشارات تحذيرية أو إنذارات.\n"
                          "1. يجب ارتداء الخوذة الواقية دائماً.\n"
                          "2. التأكد من إغلاق الماكينات بعد الاستخدام.\n"
                          "3. التبليغ الفوري عن أي تسريب للمواد الكيميائية.",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // تغليف الـ ExpansionTile بـ Card بيدي شكل احترافي للمصنع
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "ارتداء معدات الحماية  ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          "يجب على العامل ارتداء معدات الوقاية الشخصية مثل القفازات، والكمامات، والنظارات الواقية، والملابس المخصصة للحماية من التعرض لغاز HF.\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // تغليف الـ ExpansionTile بـ Card بيدي شكل احترافي للمصنع
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      " فحص المعدات بانتظام  ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          " يجب التأكد من سلامة أجهزة الاستشعار والأنابيب وأدوات الأمان قبل بدء العمل للتأكد من عدم وجود تسرب أو أعطال.\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      " تجنب التعرض المباشر",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          " يجب عدم لمس أو استنشاق غاز HF، والابتعاد عن المناطق التي تحتوي على مستويات مرتفعة من الغاز..\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "  اتباع التحذيرات والإنذارات",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          " في حالة ظهور إنذار أو تحذير، يجب مغادرة المكان فورًا وإبلاغ المسؤول. .\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "  خطوات الطوارئ  ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          "في حالة التعرض للغاز:الانتقال فورًا إلى مكان به هواء نقي.\n"
                          "1. إزالة الملابس الملوثة\n"
                          "2. غسل المنطقة المصابة بالماء\n"
                          "3.  طلب المساعدة الطبية فورًا\n"
                          "4. لإبلاغ عن الحوادث: يجب الإبلاغ فورًا عن أي تسرب أو تعرض أو حالة غير آمنة حتى لو كانت بسيطة.\n"
                          "5.  حضور التدريبات: يجب الالتزام بحضور جميع الدورات التدريبية الخاصة بالسلامة لفهم كيفية التعامل مع غاز HF بشكل صحيح.\n"
                          "6.  معرفة أرقام الطوارئ: يجب معرفة أرقام الطوارئ وأقرب مستشفى للتصرف السريع في حالات الخطر.\n"
                          "7.   التركيز والانتباه أثناء العمل: يجب تجنب التشتت أثناء العمل في المناطق الخطرة لأن السلامة تعتمد على الانتباه الكامل.\n",

                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                //english
                Text(
                  "English",
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF35424A),
                  ),
                ),
                const SizedBox(height: 5),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "General Safety Rules",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          "Always follow safety instructions and wear the required protective equipment when working in hazardous areas. Never ignore warning signs or alarms..\n"
                          "1.Always wear a safety helmet..\n"
                          "2.Ensure all machinery is turned off after use..\n"
                          "3. Report any chemical leaks immediately.",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "Wear Protective Equipment  ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          " Workers must wear proper Personal Protective Equipment (PPE) such as gloves, masks, goggles, and protective clothing to prevent exposure to HF gas..\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "Check Equipment Regularly  ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          " Always inspect sensors, pipes, and safety tools before starting work to ensure there are no leaks or malfunctions..\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      " Avoid Direct Exposure  ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          "Do not touch or inhale HF gas. Stay away from areas with high gas levels and follow the safety boundaries.\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      " Follow Warning Alerts ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          "If an alert appears or an alarm sounds, leave the area immediately and inform your supervisor.\n",
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  child: ExpansionTile(
                    shape: const Border(), // إزالة الخطوط الافتراضية
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      "   Emergency Response Steps ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).primaryColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Text(
                          "In case of exposure::Move to fresh air immediately\n"
                          "1.Remove contaminated clothing\n"
                          "2.Wash the affected area with water\n"
                          "3.Seek medical help immediately\n"
                          "4.Report Incidents Immediately: Always report any exposure, leak, or unsafe condition to your supervisor, even if it seems minor.\n"
                          "5.Attend Training Sessions: Make sure to complete all safety training programs to understand how to handle HF gas safely.\n"
                          "6.Know Emergency Contacts: Be aware of emergency numbers and the nearest medical facility in case of accidents.\n"
                          "7.Stay Alert and Focused: Avoid distractions while working in hazardous environments. Safety requires full attention at all times..\n",

                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
