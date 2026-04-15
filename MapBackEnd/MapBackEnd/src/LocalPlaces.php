<?php

declare(strict_types=1);

namespace MapBackend;

final class LocalPlaces
{
    /**
     * Curated local places inside Fayoum to improve coverage when OSM records are incomplete.
     * Coordinates are approximate and can be refined later.
     *
     * @return list<array{name:string,type:string,lat:string,lon:string,aliases:list<string>}>
     */
    public static function all(): array
    {
        return [
            ['name' => 'أفضل فنادق الفيوم', 'type' => 'hotel', 'lat' => '29.3084', 'lon' => '30.8428', 'aliases' => ['فنادق الفيوم', 'hotel fayoum']],
            ['name' => 'هرم هوارة', 'type' => 'attraction', 'lat' => '29.2566', 'lon' => '30.8990', 'aliases' => ['هوارة', 'hawara pyramid']],
            ['name' => 'مدينة كرانيس الأثرية', 'type' => 'attraction', 'lat' => '29.5360', 'lon' => '30.6990', 'aliases' => ['كرانيس', 'karanis']],
            ['name' => 'محمية وادي الحيتان', 'type' => 'attraction', 'lat' => '29.2750', 'lon' => '30.2700', 'aliases' => ['wadi al hitan', 'وادي الحيتان']],
            ['name' => 'متحف آثار كوم أوشيم', 'type' => 'museum', 'lat' => '29.5390', 'lon' => '30.7480', 'aliases' => ['كوم اوشيم', 'kom oshim museum']],
            ['name' => 'المسجد المعلق', 'type' => 'place_of_worship', 'lat' => '29.3098', 'lon' => '30.8437', 'aliases' => ['مسجد معلق']],
            ['name' => 'محمية وشلالات وادي الريان', 'type' => 'attraction', 'lat' => '29.1970', 'lon' => '30.5200', 'aliases' => ['وادي الريان', 'wadi el rayan']],
            ['name' => 'حدائق عين السيليين السياحية', 'type' => 'park', 'lat' => '29.4130', 'lon' => '30.7380', 'aliases' => ['عين السيليين', 'ain el selein']],

            ['name' => 'قهوة الحرية', 'type' => 'cafe', 'lat' => '29.3090', 'lon' => '30.8420', 'aliases' => ['الحرية قهوة']],
            ['name' => 'كافيه العمدة', 'type' => 'cafe', 'lat' => '29.3077', 'lon' => '30.8409', 'aliases' => ['مافية العمدة', 'العمدة كافيه']],
            ['name' => 'قهوة وسط البلد', 'type' => 'cafe', 'lat' => '29.3081', 'lon' => '30.8426', 'aliases' => ['وسط البلد قهوة']],
            ['name' => 'كافيه اليالي', 'type' => 'cafe', 'lat' => '29.3110', 'lon' => '30.8440', 'aliases' => ['اليالي كافيه']],
            ['name' => 'قهوة الشباب', 'type' => 'cafe', 'lat' => '29.3059', 'lon' => '30.8401', 'aliases' => ['الشباب قهوة']],
            ['name' => 'كافيه الامراء', 'type' => 'cafe', 'lat' => '29.3068', 'lon' => '30.8439', 'aliases' => ['الامراء كافيه']],
            ['name' => 'كافيه النيل', 'type' => 'cafe', 'lat' => '29.3040', 'lon' => '30.8455', 'aliases' => ['النيل كافيه']],
            ['name' => 'قهوة البحيرة', 'type' => 'cafe', 'lat' => '29.4720', 'lon' => '30.5950', 'aliases' => ['البحيرة قهوة']],

            ['name' => 'بوابة الفيوم', 'type' => 'gate', 'lat' => '29.3310', 'lon' => '30.8770', 'aliases' => ['مدخل الفيوم']],
            ['name' => 'مدخل كوم أشيم', 'type' => 'gate', 'lat' => '29.5400', 'lon' => '30.7500', 'aliases' => ['بوابة كوم اشيم']],
            ['name' => 'مدخل سنورس', 'type' => 'gate', 'lat' => '29.4050', 'lon' => '30.7400', 'aliases' => ['بوابة سنورس']],
            ['name' => 'مدخل أبشواي', 'type' => 'gate', 'lat' => '29.3580', 'lon' => '30.6810', 'aliases' => ['بوابة ابشواي']],
            ['name' => 'مدخل اطسا', 'type' => 'gate', 'lat' => '29.2380', 'lon' => '30.7910', 'aliases' => ['بوابة اطسا']],

            ['name' => 'أبو شقرة', 'type' => 'restaurant', 'lat' => '29.3090', 'lon' => '30.8440', 'aliases' => ['مطعم ابو شقره', 'abu shaqra']],
            ['name' => 'مطعم حضرموت', 'type' => 'restaurant', 'lat' => '29.3080', 'lon' => '30.8410', 'aliases' => ['hadramout']],
            ['name' => 'مطعم الأسماك على البحيرة', 'type' => 'restaurant', 'lat' => '29.4730', 'lon' => '30.5960', 'aliases' => ['مطعم الاسماك علي البحيره']],
            ['name' => 'مطعم كنتاكي الفيوم', 'type' => 'restaurant', 'lat' => '29.3100', 'lon' => '30.8460', 'aliases' => ['kfc fayoum', 'كنتاكي الفيوم']],
            ['name' => 'مطعم بيتزا كينج', 'type' => 'restaurant', 'lat' => '29.3070', 'lon' => '30.8445', 'aliases' => ['مصطم بيتزا كينج', 'pizza king']],
            ['name' => 'مطعم الشبراوي', 'type' => 'restaurant', 'lat' => '29.3061', 'lon' => '30.8423', 'aliases' => ['el shabrawy']],
            ['name' => 'مطعم البرنس', 'type' => 'restaurant', 'lat' => '29.3049', 'lon' => '30.8431', 'aliases' => ['el prince']],
            ['name' => 'مطعم الريف', 'type' => 'restaurant', 'lat' => '29.3038', 'lon' => '30.8415', 'aliases' => ['al reef']],

            ['name' => 'مدرسة الفيوم الثانوية للبنات', 'type' => 'school', 'lat' => '29.3095', 'lon' => '30.8418', 'aliases' => ['ثانوية بنات الفيوم']],
            ['name' => 'مدرسة جمال عبدالناصر الثانوية', 'type' => 'school', 'lat' => '29.3112', 'lon' => '30.8462', 'aliases' => ['جمال عبد الناصر الثانوية']],
            ['name' => 'مدرسة الصداقة الفرنسية', 'type' => 'school', 'lat' => '29.3130', 'lon' => '30.8450', 'aliases' => ['الصداقة الفرنسيه']],
            ['name' => 'مدرسة المستقبل الخاصة', 'type' => 'school', 'lat' => '29.3140', 'lon' => '30.8470', 'aliases' => ['المستقبل الخاصة']],
            ['name' => 'مدرسة الرسالة', 'type' => 'school', 'lat' => '29.3065', 'lon' => '30.8408', 'aliases' => ['مدرسه الرسالة']],
            ['name' => 'مدرسة الشهيد أحمد زكي', 'type' => 'school', 'lat' => '29.3089', 'lon' => '30.8476', 'aliases' => ['الشهيد احمد زكي']],

            ['name' => 'البنك الأهلي المصري', 'type' => 'bank', 'lat' => '29.3082', 'lon' => '30.8430', 'aliases' => ['البنك الاهلي المصري', 'nbe']],
            ['name' => 'بنك مصر', 'type' => 'bank', 'lat' => '29.3074', 'lon' => '30.8422', 'aliases' => ['banque misr']],
            ['name' => 'بنك القاهرة', 'type' => 'bank', 'lat' => '29.3091', 'lon' => '30.8452', 'aliases' => ['bank cairo']],
            ['name' => 'بنك الاسكندرية', 'type' => 'bank', 'lat' => '29.3078', 'lon' => '30.8448', 'aliases' => ['bank alexandria']],
            ['name' => 'بنك CIB', 'type' => 'bank', 'lat' => '29.3105', 'lon' => '30.8459', 'aliases' => ['commercial international bank']],
            ['name' => 'بنك QNB الأهلي', 'type' => 'bank', 'lat' => '29.3069', 'lon' => '30.8436', 'aliases' => ['qnb', 'qnb ahly']],

            ['name' => 'صيدليات العزبي', 'type' => 'pharmacy', 'lat' => '29.3093', 'lon' => '30.8438', 'aliases' => ['العزبي']],
            ['name' => 'صيدليات سيف', 'type' => 'pharmacy', 'lat' => '29.3087', 'lon' => '30.8443', 'aliases' => ['سيف']],
            ['name' => 'صيدلية دكتور أحمد', 'type' => 'pharmacy', 'lat' => '29.3071', 'lon' => '30.8427', 'aliases' => ['صيدلية د احمد']],
            ['name' => 'صيدلية الرحمة', 'type' => 'pharmacy', 'lat' => '29.3062', 'lon' => '30.8419', 'aliases' => ['الرحمة']],
            ['name' => 'صيدلية النور', 'type' => 'pharmacy', 'lat' => '29.3057', 'lon' => '30.8433', 'aliases' => ['النور']],
            ['name' => 'صيدلية الحياة', 'type' => 'pharmacy', 'lat' => '29.3048', 'lon' => '30.8420', 'aliases' => ['صيدالية الحياة', 'الحياة']],

            ['name' => 'مترو ماركت', 'type' => 'supermarket', 'lat' => '29.3083', 'lon' => '30.8444', 'aliases' => ['metro market']],
            ['name' => 'خير زمان ماركت', 'type' => 'supermarket', 'lat' => '29.3076', 'lon' => '30.8450', 'aliases' => ['خير زمان']],
            ['name' => 'أولاد رجب', 'type' => 'supermarket', 'lat' => '29.3099', 'lon' => '30.8465', 'aliases' => ['اولاد رجب']],
            ['name' => 'سوق المدينة', 'type' => 'market', 'lat' => '29.3067', 'lon' => '30.8407', 'aliases' => ['market city']],
            ['name' => 'ماركت الحمد', 'type' => 'supermarket', 'lat' => '29.3056', 'lon' => '30.8417', 'aliases' => ['الحمد ماركت']],
            ['name' => 'ماركت الايمان', 'type' => 'supermarket', 'lat' => '29.3047', 'lon' => '30.8429', 'aliases' => ['الايمان ماركت']],
            ['name' => 'هايبر الفيوم', 'type' => 'supermarket', 'lat' => '29.3125', 'lon' => '30.8480', 'aliases' => ['hyper fayoum']],

            ['name' => 'محطة قطار الفيوم', 'type' => 'station', 'lat' => '29.3079', 'lon' => '30.8473', 'aliases' => ['fayoum railway station']],
            ['name' => 'موقف الفيوم العمومي', 'type' => 'bus_station', 'lat' => '29.3145', 'lon' => '30.8412', 'aliases' => ['موقف الفيوم']],
            ['name' => 'موقف سنورس', 'type' => 'bus_station', 'lat' => '29.4060', 'lon' => '30.7390', 'aliases' => ['موقف سنورس العمومي']],
            ['name' => 'موقف أبشواي', 'type' => 'bus_station', 'lat' => '29.3585', 'lon' => '30.6800', 'aliases' => ['موقف ابشواي']],
            ['name' => 'موقف اطسا', 'type' => 'bus_station', 'lat' => '29.2384', 'lon' => '30.7905', 'aliases' => ['موقف اطسا العمومي']],
        ];
    }
}
