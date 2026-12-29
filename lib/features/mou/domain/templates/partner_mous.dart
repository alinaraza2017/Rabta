import 'mou_template.dart';

/// Template Method pattern: academic partners.
class UniversityMou extends MouTemplate {
  const UniversityMou();

  @override
  String get title => 'Academic Collaboration MOU';
  @override
  String get partnerRole => 'University';
  @override
  String get purpose =>
      'The parties will work together to give students learning, networking '
      'and career opportunities.';
  @override
  List<String> get standardTerms => const [
    'Activities on campus follow the policies of the University.',
    'Student data is shared only with consent and only for this event.',
  ];
}

/// Template Method pattern: food sponsors and vendors.
class FoodBrandMou extends MouTemplate {
  const FoodBrandMou();

  @override
  String get title => 'Food Partnership MOU';
  @override
  String get partnerRole => 'Food Partner';
  @override
  String get purpose =>
      'The Food Partner will serve or sponsor food and beverages for the '
      'event in return for agreed brand visibility.';
  @override
  List<String> get standardTerms => const [
    'All food is halal and meets the hygiene rules of the local food '
        'authority.',
    'The Food Partner is responsible for its staff, stall and waste.',
  ];
}

/// Template Method pattern: technology companies.
class TechCompanyMou extends MouTemplate {
  const TechCompanyMou();

  @override
  String get title => 'Technology Partnership MOU';
  @override
  String get partnerRole => 'Technology Partner';
  @override
  String get purpose =>
      'The Technology Partner will support the event with tools, expertise '
      'or sponsorship.';
  @override
  List<String> get standardTerms => const [
    'Each party keeps ownership of its own software, content and trademarks.',
    'Confidential information is not disclosed to third parties.',
  ];
}

/// Template Method pattern: societies and any other partner.
class GeneralMou extends MouTemplate {
  const GeneralMou();

  @override
  String get title => 'Collaboration MOU';
  @override
  String get partnerRole => 'Partner';
  @override
  String get purpose => 'The parties will organise the event together.';
  @override
  List<String> get standardTerms => const [
    'Each party covers its own costs unless agreed otherwise in writing.',
  ];
}
