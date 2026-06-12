import 'package:aove360/ui/academy/widgets/academy_recipes_tab.dart';
import 'package:flutter/material.dart';

class AdminAcademyPage extends StatelessWidget {
  const AdminAcademyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AcademyRecipesTab(isAdminMode: true);
  }
}
