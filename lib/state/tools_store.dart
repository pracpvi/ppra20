import 'package:flutter/foundation.dart';
import '../data/models.dart';

class ToolsStore extends ChangeNotifier {
  bool loading = true;
  List<Checklist> checklists = [];
  List<GlossaryItem> glossary = [];

  Future<void> load() async {
    loading = true;
    notifyListeners();

    checklists = [
      Checklist(stage: 'Planning', items: [
        'Confirm need, scope, and budget approval.',
        'Choose procurement method (open competitive unless justified).',
        'Draft specs/BoQ without brand bias.',
        'Set realistic timeline for bid period and evaluation.',
      ]),
      Checklist(stage: 'Tendering', items: [
        'Publish notice in required channels.',
        'Issue bidding documents + clarifications properly.',
        'Maintain equal information to all bidders.',
        'Record bid receiving/opening process.',
      ]),
      Checklist(stage: 'Evaluation & Award', items: [
        'Use pre-disclosed criteria only.',
        'Document evaluation and committee minutes.',
        'Seek approvals per delegation of powers.',
        'Publish award information where required.',
      ]),
      Checklist(stage: 'Contract & Delivery', items: [
        'Ensure contract matches bid terms and SBD.',
        'Track performance, milestones, LDs, variations.',
        'Maintain payment records and acceptance certificates.',
      ]),
      Checklist(stage: 'Complaints', items: [
        'Log complaint with date/time and acknowledgement.',
        'Follow complaint handling timelines.',
        'Maintain transparent record of decisions.',
      ]),
    ];

    glossary = [
      GlossaryItem(term: 'Bid Security', meaning: 'A financial guarantee submitted with a bid to discourage frivolous offers.'),
      GlossaryItem(term: 'Single Source', meaning: 'Procurement from one supplier only. Must be justified and documented.'),
      GlossaryItem(term: 'Evaluation Criteria', meaning: 'Pre-disclosed factors used to assess bids. Cannot be changed mid-process.'),
      GlossaryItem(term: 'Responsive Bid', meaning: 'A bid that meets all material requirements of the bidding document.'),
      GlossaryItem(term: 'Blacklisting', meaning: 'Restricting a supplier/contractor due to misconduct or poor performance, per rules.'),
    ];

    loading = false;
    notifyListeners();
  }
}
