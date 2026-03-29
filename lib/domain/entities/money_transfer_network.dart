enum TransferNetwork {
  hpFast('HP Fast', 'إتش بي فاست', 'assets/logos/hp_fast.png'),
  almumayaz('Al-Mumayaz Express', 'المميز إكسبرس', 'assets/logos/almumayaz.png'),
  alakwaa('Al-Akwa\'a Money', 'الأكوع موني', 'assets/logos/alakwaa.png'),
  barq('Barq Express', 'برق إكسبرس', 'assets/logos/barq.png'),
  alnajm('Al-Najm', 'النجم', 'assets/logos/alnajm.png'),
  yemenExpress('Yemen Express', 'يمن إكسبرس', 'assets/logos/yemen_express.png'),
  dadiah('Dadiah', 'داديه', 'assets/logos/dadiah.png'),
  alhattar('Al-Hattar', 'الهتار', 'assets/logos/alhattar.png');

  final String englishName;
  final String arabicName;
  final String logoPath;
  const TransferNetwork(this.englishName, this.arabicName, this.logoPath);
}
