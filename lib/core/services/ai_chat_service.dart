import 'dart:math';

/// AI Chat servisi - Simüle edilmiş akıllı yanıtlar
class AiChatService {
  // Konu bazlı akıllı yanıtlar
  static final Map<String, List<String>> _topicResponses = {
    'matematik': [
      'Matematik çalışırken önce teorik bilgiyi öğren, sonra bol bol soru çöz. Her gün düzenli çalışman önemli! 📊',
      'Matematikte başarının sırrı tekrar ve pratik. Anlamadığın konuları es geçme, üzerine git! 🎯',
      'Formülleri ezberlemek yerine nasıl türetildiğini anlamaya çalış. Bu uzun vadede çok işine yarayacak! 💡',
    ],
    'fonksiyon': [
      'Fonksiyonlarda en önemli konu tanım kümesi ve değer kümesi. Önce bunları iyice anla! 📈',
      'Grafik çizimi yaparak fonksiyonları görselleştir. Bu, sınavda hızlı çözüm yapmanı sağlar. ✏️',
      'Kompoze fonksiyon sorularında işlem sırasına dikkat et: (fog)(x) = f(g(x)) 🎓',
    ],
    'türev': [
      'Türev, değişim hızıdır. Geometrik yorumu: Teğet doğrusunun eğimi. Bunu anladıktan sonra kurallar kolay gelir! 📐',
      'Türev alma kurallarını ezberlemek yerine, limit tanımından nasıl geldiğini bir kere iyice öğren. 💪',
      'Uygulamalı türev sorularında grafiği çiz, maksimum-minimum noktaları bul. Pratik yap! 🚀',
    ],
    'fizik': [
      'Fizik formülleri ezberlenecek şeyler değil, mantığını anla! Her formülün bir hikayesi var. 🔬',
      'Birimlere dikkat et! Fizik sorularında birim hatası yapılmamalı. CGS, SI sistemlerini iyi bil. ⚡',
      'Vektör konusunu iyi öğren, fizikteki birçok konu vektörlerle ilişkili. 🎯',
    ],
    'hareket': [
      'Hareket konusunda grafikleri yorumlamayı öğren. Hız-zaman grafiği yerdeğiştirmeyi verir! 🚗',
      'Serbest düşme ve düşey atış sorularında yönü belirle. Yukarı (+), aşağı (-) olarak al. 📉',
      'Eğik atışta yatay ve düşey bileşenleri ayır. Bu soruları kolaylaştırır! 🎯',
    ],
    'türkçe': [
      'Türkçe için bol okuma yap. Gazete, roman, makale oku. Kelime haznen artacak! 📚',
      'Paragraf sorularında ana fikri bulmak için ilk ve son cümlelere odaklan. ✨',
      'Yazım kurallarını ve noktalama işaretlerini iyi bil. Bunlar kolay puan! ✅',
    ],
    'edebiyat': [
      'Edebiyat akımlarını kronolojik sırayla öğren. Dönemin sosyal yapısıyla ilişkilendir. 📖',
      'Şairlerin ve yazarların özelliklerini karıştırma. Her birinin kendine özgü tarzı var. 🎭',
      'Nazım birimlerini ve şekilleri iyi bil. Ölçü, uyak gibi konular sıkça çıkar! 📝',
    ],
    'kimya': [
      'Periyodik tabloyu iyi öğren! Elementlerin özellikleri tablodaki yerinden anlaşılır. 🧪',
      'Mol kavramını iyice anla, kimyanın temeli budur. Mol hesabı yapabilmek çok önemli! ⚗️',
      'Denklem denkleştirmede atom sayılarını eşitle. Pratik yaparak hızlan! 🔬',
    ],
    'biyoloji': [
      'Biyolojide şemalar çok önemli! Her konunun şemasını çiz, ilişkileri kur. 🧬',
      'Hücre bölünmesi konusunu iyi bil. Mitoz ve mayoz farkını anla. 🔬',
      'Ekosistem konusunda enerji akışını ve besin zincirini iyi öğren. 🌱',
    ],
    'çalışma': [
      'Pomodoro tekniği kullan: 25 dk çalış, 5 dk mola ver. Konsantrasyonunu korur! ⏰',
      'Her gün aynı saatlerde çalışmaya çalış. Vücudun bunu alışkanlık haline getirir. 📅',
      'Önce zor konuları çalış, enerjinin yüksek olduğu zamanlarda. Kolay konuları sona bırak. 💪',
    ],
    'sınav': [
      'Sınav günü erkenden kalk, rahat ol. Stres yapma, elinden geleni yap! 😌',
      'Sınav sırasında takıldığın soruyu atla, sonra dön. Zaman çok önemli! ⏱️',
      'Kolay sorularla başla, özgüvenini artır. Sonra zor sorulara geç. 🎯',
    ],
  };

  // Genel motivasyon ve öneriler
  static final List<String> _generalResponses = [
    'Harika bir soru! 💡 Hangi konuda yardım istiyorsun? Matematik, Fizik, Türkçe, yoksa çalışma stratejileri mi?',
    'Başarı, küçük adımların toplamıdır. Sen harikasın, devam et! 🌟',
    'Her gün biraz ilerlesen bile, yıl sonunda çok büyük bir yol kat etmiş olursun! 🚀',
    'Anlamadığın bir konu mu var? Sorunu detaylandır, yardımcı olayım! 🎓',
    'Düzenli çalışma her şeyin temelidir. Pes etme, başarı çok yakın! 💪',
    'Hangi konuda zorlandığını söylersen, sana özel stratejiler verebilirim! 📚',
  ];

  /// Kullanıcı mesajına göre AI yanıtı üret
  static Future<String> getAiResponse(String userMessage) async {
    // Simülasyon için küçük bir gecikme
    await Future.delayed(const Duration(milliseconds: 800));

    final messageLower = userMessage.toLowerCase();

    // Konu bazlı yanıtlar
    for (var topic in _topicResponses.keys) {
      if (messageLower.contains(topic)) {
        final responses = _topicResponses[topic]!;
        return responses[Random().nextInt(responses.length)];
      }
    }

    // Anahtar kelime kontrolleri
    if (messageLower.contains('nasıl') && messageLower.contains('çalış')) {
      return 'Düzenli ve planlı çalışma en etkili yöntemdir! 📚\n\n'
          '1. Günlük hedef belirle\n'
          '2. Pomodoro tekniği kullan (25dk çalış, 5dk mola)\n'
          '3. Anlamadığın yerleri not et\n'
          '4. Bol soru çöz\n\n'
          'Sen yaparsın! 💪';
    }

    if (messageLower.contains('motivasyon') ||
        messageLower.contains('yorgun')) {
      return 'Bazen yorulmak normal! 😊 Kısa bir mola ver, biraz yürüyüş yap. '
          'Sonra küçük bir hedefle başla. Başarı hissi seni motive edecek! 🌟';
    }

    if (messageLower.contains('stres') || messageLower.contains('kaygı')) {
      return 'Stres yapmana gerek yok! 😌 Elinden gelenin en iyisini yap. '
          'Derin nefes al, pozitif düşün. Her gün biraz ilerliyorsun! 🧘‍♂️';
    }

    if (messageLower.contains('plan') || messageLower.contains('program')) {
      return 'Çalışma planı yapman harika! 📅\n\n'
          'İpuçları:\n'
          '• Zayıf olduğun konulara öncelik ver\n'
          '• Günde en az 3-4 saat net çalışma\n'
          '• Haftalık hedefler belirle\n'
          '• Düzenli deneme çöz\n\n'
          'Planlı çalışma = Başarı! 🎯';
    }

    if (messageLower.contains('soru') || messageLower.contains('problem')) {
      return 'Soru çözmek çok önemli! 📝 Her gün düzenli soru çöz. '
          'Yanlış yaptığın soruları tekrar et. Hata yapmak öğrenmenin bir parçası! 💡';
    }

    // Selamlaşma
    if (messageLower.contains('merhaba') || messageLower.contains('selam')) {
      return 'Merhaba! 👋 Ben senin AI çalışma koçunum. '
          'Ders çalışma, sınav stratejileri veya konu anlatımı konusunda yardımcı olabilirim. '
          'Ne öğrenmek istersin? 📚';
    }

    if (messageLower.contains('teşekkür') || messageLower.contains('sağol')) {
      return 'Rica ederim! 😊 Başarılar dilerim! Her zaman buradayım. 🌟';
    }

    // Genel yanıt
    return _generalResponses[Random().nextInt(_generalResponses.length)];
  }

  /// Hızlı başlangıç önerileri
  static List<String> getQuickSuggestions() {
    return [
      'Matematik nasıl çalışılır?',
      'Fonksiyon konusunda ipucu',
      'Fizik çalışma stratejisi',
      'Sınav öncesi ne yapmalıyım?',
      'Motivasyonum düştü, yardım',
      'Çalışma planı oluştur',
    ];
  }
}
