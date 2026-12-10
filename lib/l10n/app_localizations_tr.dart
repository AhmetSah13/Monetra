// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Monetra';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navActivity => 'İşlemler';

  @override
  String get navPlan => 'Plan';

  @override
  String get navInsights => 'Analiz';

  @override
  String get navAccounts => 'Hesaplar';

  @override
  String get settings => 'Ayarlar';

  @override
  String get budgets => 'Bütçeler';

  @override
  String get savingsGoals => 'Birikim hedefleri';

  @override
  String get recurring => 'Düzenli';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get continueLabel => 'Devam et';

  @override
  String get done => 'Tamamlandı';

  @override
  String get undo => 'Geri al';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get refresh => 'Yenile';

  @override
  String get seeAll => 'Tümünü gör';

  @override
  String get amount => 'Tutar';

  @override
  String get date => 'Tarih';

  @override
  String get clearDate => 'Tarihi kaldır';

  @override
  String get currency => 'Para birimi';

  @override
  String get category => 'Kategori';

  @override
  String get account => 'Hesap';

  @override
  String get noteOptional => 'Not (isteğe bağlı)';

  @override
  String get income => 'Gelir';

  @override
  String get expense => 'Gider';

  @override
  String get expenses => 'Giderler';

  @override
  String get net => 'Net';

  @override
  String get transfer => 'Transfer';

  @override
  String get transfers => 'Transferler';

  @override
  String get all => 'Tümü';

  @override
  String get from => 'Gönderen';

  @override
  String get to => 'Alan';

  @override
  String get invalidAmount => 'Geçerli bir tutar girin, örneğin 1250,50';

  @override
  String get enterName => 'Bir ad girin';

  @override
  String get chooseAccount => 'Bir hesap seçin';

  @override
  String get typeCash => 'Nakit';

  @override
  String get typeBank => 'Banka';

  @override
  String get typeSavings => 'Birikim';

  @override
  String get catSalary => 'Maaş';

  @override
  String get catFreelance => 'Serbest iş';

  @override
  String get catInvestment => 'Yatırım';

  @override
  String get catOtherIncome => 'Diğer gelir';

  @override
  String get catGroceries => 'Market';

  @override
  String get catDining => 'Yeme içme';

  @override
  String get catTransport => 'Ulaşım';

  @override
  String get catHousing => 'Konut';

  @override
  String get catUtilities => 'Faturalar';

  @override
  String get catHealth => 'Sağlık';

  @override
  String get catShopping => 'Alışveriş';

  @override
  String get catEntertainment => 'Eğlence';

  @override
  String get catEducation => 'Eğitim';

  @override
  String get catOtherExpense => 'Diğer';

  @override
  String get errTransferEdit => 'Transferler düzenlenemez.';

  @override
  String get errCategoryType => 'İşlem türüne uygun bir kategori seçin.';

  @override
  String get errCurrencyMismatch => 'Para birimi hesapla aynı olmalı.';

  @override
  String get errTxnMissing => 'Bu işlem artık mevcut değil.';

  @override
  String get errSameAccount => 'İki farklı hesap seçin.';

  @override
  String get errTransferCurrency => 'İki hesabın para birimi aynı olmalı.';

  @override
  String errInsufficient(String account) {
    return '$account hesabında bakiye yetersiz.';
  }

  @override
  String get errAmount => 'Sıfırdan büyük geçerli bir tutar girin.';

  @override
  String get errAccountMissing => 'Hesap bulunamadı.';

  @override
  String get errArchived => 'Arşivlenmiş hesaplar salt okunurdur.';

  @override
  String get errOverdraw => 'Biriken tutardan fazlasını çekemezsiniz.';

  @override
  String get errChooseCategory => 'Bir kategori seçin.';

  @override
  String archiveTitle(String name) {
    return '$name arşivlensin mi?';
  }

  @override
  String get archiveBody =>
      'Bakiyesi toplamlardan çıkar ve hesap salt okunur olur. Geçmiş saklanır; istediğiniz zaman geri alabilirsiniz.';

  @override
  String get archive => 'Arşivle';

  @override
  String get restore => 'Geri yükle';

  @override
  String get accountNotFound => 'Hesap bulunamadı';

  @override
  String get mayBeRemoved => 'Silinmiş olabilir.';

  @override
  String get addTransaction => 'İşlem ekle';

  @override
  String get archivedReadOnly => 'Arşivlendi · salt okunur';

  @override
  String typeBalance(String type) {
    return '$type bakiyesi';
  }

  @override
  String get history => 'Geçmiş';

  @override
  String get noAccountTxns => 'Bu hesapta henüz işlem yok.';

  @override
  String get addAccount => 'Hesap ekle';

  @override
  String get noAccounts => 'Henüz hesap yok';

  @override
  String get noAccountsBody =>
      'Başlamak için nakit, banka veya birikim hesabı ekleyin.';

  @override
  String totalIn(String code) {
    return 'Toplam $code';
  }

  @override
  String get active => 'Aktif';

  @override
  String get archived => 'Arşivlenmiş';

  @override
  String get newAccount => 'Yeni hesap';

  @override
  String get editAccount => 'Hesabı düzenle';

  @override
  String get accountName => 'Hesap adı';

  @override
  String get openingBalance => 'Açılış bakiyesi';

  @override
  String monthsN(String n) {
    return '$n ay';
  }

  @override
  String get nothingToChart => 'Henüz grafik verisi yok';

  @override
  String nothingToChartBody(String code) {
    return '$code gelir ve giderleri burada görünecek.';
  }

  @override
  String get incomeAndExpenses => 'Gelir ve giderler';

  @override
  String get monthlyNet => 'Aylık net';

  @override
  String get spendingByCategory => 'Kategoriye göre harcama';

  @override
  String get noExpensesPeriod => 'Bu dönemde gider yok.';

  @override
  String get spent => 'Harcanan';

  @override
  String amountOf(String part, String total) {
    return '$part / $total';
  }

  @override
  String get overBudget => 'bütçe aşıldı';

  @override
  String get left => 'kaldı';

  @override
  String get previousMonth => 'Önceki ay';

  @override
  String get nextMonth => 'Sonraki ay';

  @override
  String get noBudgets => 'Bu ay bütçe yok';

  @override
  String get noBudgetsBody =>
      'Takip etmek için bir kategoriye harcama sınırı belirleyin.';

  @override
  String get addBudget => 'Bütçe ekle';

  @override
  String get copyLastMonth => 'Geçen ayı kopyala';

  @override
  String get newBudget => 'Yeni bütçe';

  @override
  String get editBudget => 'Bütçeyi düzenle';

  @override
  String get monthlyLimit => 'Aylık sınır';

  @override
  String get welcomeTitle => 'Paranız tek bir yerde';

  @override
  String get welcomeBody =>
      'İlk hesabınızı ekleyin veya sentetik demo verisiyle keşfedin.';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get loadDemo => 'Demo verisi yükle';

  @override
  String get spendingThisMonth => 'Bu ayki harcamalar';

  @override
  String get noSpendingMonth => 'Bu ay harcama kaydı yok.';

  @override
  String get noBudgetsMonth => 'Bu ay için bütçe belirlenmedi.';

  @override
  String get recentActivity => 'Son işlemler';

  @override
  String get noTxnsYet => 'Henüz işlem yok.';

  @override
  String totalBalance(String code) {
    return 'Toplam bakiye · $code';
  }

  @override
  String get noGoals => 'Bir şey için biriktirin';

  @override
  String get noGoalsBody => 'Bir hedef oluşturun ve ona para ayırın.';

  @override
  String get addGoal => 'Hedef ekle';

  @override
  String get goalsHint =>
      'Hedefler mevcut paranızı ayırır; hesap bakiyelerini değiştirmez.';

  @override
  String get goalReached => 'Hedefe ulaşıldı';

  @override
  String get noTargetDate => 'Hedef tarihi yok';

  @override
  String byDate(String date) {
    return 'Hedef: $date';
  }

  @override
  String get addMoney => 'Para ekle';

  @override
  String get withdraw => 'Çek';

  @override
  String get addToGoal => 'Hedefe ekle';

  @override
  String get add => 'Ekle';

  @override
  String get newGoal => 'Yeni hedef';

  @override
  String get editGoal => 'Hedefi düzenle';

  @override
  String get goalName => 'Hedef adı';

  @override
  String get targetAmount => 'Hedef tutar';

  @override
  String get targetDateOptional => 'Hedef tarihi (isteğe bağlı)';

  @override
  String get searchHint => 'Not ve kategorilerde ara';

  @override
  String get noTxnsTitle => 'Henüz işlem yok';

  @override
  String get noTxnsBody => 'İlk gelir veya giderinizi ekleyin.';

  @override
  String get noMatch => 'Eşleşme yok';

  @override
  String get noMatchBody => 'Başka bir arama veya filtre deneyin.';

  @override
  String get noActiveAccount => 'Aktif hesap yok';

  @override
  String get noActiveAccountBody => 'İşlem eklemeden önce bir hesap oluşturun.';

  @override
  String get editTransaction => 'İşlemi düzenle';

  @override
  String get newTransaction => 'Yeni işlem';

  @override
  String noOtherAccount(String code) {
    return '$code kullanan başka aktif hesap yok.';
  }

  @override
  String get deleteTransferTitle => 'Transfer silinsin mi?';

  @override
  String get deleteTransferBody => 'Transferin her iki tarafı da kaldırılacak.';

  @override
  String get txnDeleted => 'İşlem silindi';

  @override
  String get eraseWarning =>
      'Önce bu cihazdaki tüm hesaplar, işlemler, bütçeler ve hedefler kalıcı olarak silinecek.';

  @override
  String get appearance => 'Görünüm';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get formats => 'Dil ve biçimler';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Cihaz dili';

  @override
  String get automatic => 'Otomatik';

  @override
  String get mainCurrency => 'Ana para birimi';

  @override
  String get numbers => 'Sayılar';

  @override
  String get dates => 'Tarihler';

  @override
  String get data => 'Veriler';

  @override
  String get demoSubtitle => 'Sentetik örnek veriler';

  @override
  String get loadDemoTitle => 'Demo verisi yüklensin mi?';

  @override
  String get eraseAll => 'Tüm verileri sil';

  @override
  String get eraseAllTitle => 'Tüm veriler silinsin mi?';

  @override
  String get exchangeRates => 'Döviz kurları';

  @override
  String estimatedTotal(String code) {
    return 'Tahmini toplam ($code)';
  }

  @override
  String estimateNote(String date) {
    return 'Güncel kurla tahmin, $date';
  }

  @override
  String get staleSuffix => 'güncel olmayabilir';

  @override
  String excludedNote(String codes) {
    return 'Kur olmadığı için dahil değil: $codes';
  }

  @override
  String get rateUnavailable => 'Döviz kuru yok. İnternete bağlanıp yenileyin.';

  @override
  String convertedTitle(String code) {
    return 'Tüm para birimleri ($code)';
  }

  @override
  String get convertedNote =>
      'Her işlem kendi tarihindeki kurla çevrilir. Özgün tutarlar değişmez.';

  @override
  String txnsExcluded(String n) {
    return 'Kuru bulunmayan $n işlem dahil edilmedi.';
  }

  @override
  String rateDate(String date) {
    return '$date tarihli kurlar';
  }

  @override
  String get ratesStale => 'Bu kurlar dört günden eski.';

  @override
  String get ratesOffline => 'Yenilenemedi. Kayıtlı kurlar gösteriliyor.';

  @override
  String get ratesSource =>
      'Frankfurter üzerinden Avrupa Merkez Bankası referans kurları. İş günleri yayımlanır; yalnızca bilgi amaçlıdır.';

  @override
  String get noRecurring => 'Henüz düzenli işlem yok';

  @override
  String get noRecurringBody =>
      'Maaş, kira veya abonelik ekleyin. Vadesi geldiğinde Monetra kaydeder.';

  @override
  String get addRecurring => 'Düzenli işlem ekle';

  @override
  String get newRecurring => 'Yeni düzenli işlem';

  @override
  String get editRecurring => 'Düzenli işlemi düzenle';

  @override
  String get name => 'Ad';

  @override
  String get repeat => 'Tekrar';

  @override
  String get weekly => 'Haftalık';

  @override
  String get monthly => 'Aylık';

  @override
  String get yearly => 'Yıllık';

  @override
  String get nextDate => 'Sonraki tarih';

  @override
  String get subscription => 'Abonelik';

  @override
  String get subscriptions => 'Abonelikler';

  @override
  String perYear(String amount) {
    return 'Yılda $amount';
  }

  @override
  String get remindMe => 'Günü geldiğinde hatırlat';

  @override
  String get remindHint => 'Yaklaşık 09:00. Sistem daha geç iletebilir.';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get pausedArchived => 'Duraklatıldı: hesap arşivde';

  @override
  String get activeRule => 'Aktif';

  @override
  String nextOn(String date) {
    return 'Sonraki: $date';
  }

  @override
  String get recurringHint =>
      'Vadesi gelen işlemler Monetra açıldığında kaydedilir.';

  @override
  String recordedN(String n) {
    return 'Kaydedilen düzenli işlem: $n';
  }

  @override
  String get notificationsDenied =>
      'Monetra bildirimleri kapalı. Sistem ayarlarından izin verin.';

  @override
  String reminderTitle(String name) {
    return '$name bugün vadesinde';
  }

  @override
  String get reminderBody => 'Kaydetmek için Monetra uygulamasını açın.';

  @override
  String get reminderChannel => 'Düzenli işlem hatırlatmaları';

  @override
  String get security => 'Güvenlik';

  @override
  String get appLock => 'Uygulama kilidi';

  @override
  String get appLockHint =>
      'Parmak izi, yüz veya ekran kilidi. Cihazdaki veriler ayrıca şifrelenmez.';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get unlockReason => 'Monetra kilidini açın';

  @override
  String get locked => 'Monetra kilitli';

  @override
  String get authUnavailable =>
      'Parmak izi, yüz veya ekran kilidi ayarlı değil. Sistem ayarlarından ekleyin.';

  @override
  String get authLockedOut => 'Çok fazla deneme. Daha sonra tekrar deneyin.';

  @override
  String get authFailed => 'Kimliğiniz doğrulanamadı.';

  @override
  String get authCancelled => 'Doğrulama iptal edildi.';

  @override
  String get reports => 'Raporlar ve dışa aktarma';

  @override
  String get exportCsv => 'İşlemleri dışa aktar (CSV)';

  @override
  String get exportCsvHint => 'Özgün para birimleriyle tüm geçmiş';

  @override
  String get monthlyPdf => 'Aylık rapor (PDF)';

  @override
  String get monthlyPdfHint => 'Her para birimi ayrı bölümde';

  @override
  String get exportFailed => 'Rapor oluşturulamadı.';

  @override
  String get reportTitle => 'Aylık finans raporu';

  @override
  String get reportEmpty => 'Bu ayda hareket yok.';

  @override
  String get budgetSummary => 'Bütçe özeti';

  @override
  String get limit => 'Sınır';

  @override
  String get remaining => 'Kalan';

  @override
  String get type => 'Tür';

  @override
  String get note => 'Not';

  @override
  String get transferOut => 'Giden transfer';

  @override
  String get transferIn => 'Gelen transfer';

  @override
  String get transferId => 'Transfer No';

  @override
  String get reportFooter =>
      'Transferler dahil değildir. Para birimleri birleştirilmez.';

  @override
  String get backup => 'Bulut yedekleme';

  @override
  String get backupHint => 'Firebase ile isteğe bağlı, elle yedekleme';

  @override
  String get backupDisabled =>
      'Bu sürümde Firebase yapılandırması yok. Diğer her şey onsuz çalışır.';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Parola';

  @override
  String get invalidEmail => 'Geçerli bir e-posta adresi girin';

  @override
  String get invalidPassword => 'En az 6 karakter kullanın';

  @override
  String get signIn => 'Oturum aç';

  @override
  String get signUp => 'Hesap oluştur';

  @override
  String get signOut => 'Oturumu kapat';

  @override
  String signedInAs(String email) {
    return 'Oturum: $email';
  }

  @override
  String get signInFailed =>
      'Oturum açılamadı. Bilgilerinizi ve bağlantınızı kontrol edin.';

  @override
  String get backUpNow => 'Şimdi yedekle';

  @override
  String get backUpNowHint => 'Önceki bulut yedeğinizin yerini alır';

  @override
  String get restoreBackup => 'Yedeği geri yükle';

  @override
  String get restoreHint => 'Bu cihazdaki tüm finansal verilerin yerini alır';

  @override
  String get restoreTitle => 'Yerel veriler değiştirilsin mi?';

  @override
  String restoreBody(String date, String accounts, String txns) {
    return '$date tarihli yedekte $accounts hesap ve $txns işlem var. Bu cihazdaki her şeyin yerini alacak.';
  }

  @override
  String get replace => 'Değiştir';

  @override
  String get backupDone => 'Yedekleme tamamlandı';

  @override
  String get restoreDone => 'Yedek geri yüklendi';

  @override
  String get noBackup => 'Bu hesapta yedek bulunamadı.';

  @override
  String get backupInvalid =>
      'Yedek bozuk veya uyumsuz bir sürümden. Hiçbir şey değiştirilmedi.';

  @override
  String get cloudFailed => 'Yedekleme hizmetine ulaşılamadı.';
}
