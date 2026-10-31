import 'package:flutter/material.dart';

class TaskTemplate {
  final String title;
  final String description;
  final String category;
  final String skillTag;
  final int defaultPoints;
  final bool requiresPhoto;
  final IconData icon;

  const TaskTemplate({
    required this.title,
    required this.description,
    required this.category,
    required this.skillTag,
    required this.defaultPoints,
    this.requiresPhoto = false,
    required this.icon,
  });

  static const List<TaskTemplate> stockTasks = [
    // Morning Routine
    TaskTemplate(
      title: 'Wake up on time',
      description: 'Rise and shine! Start your day with discipline.',
      category: 'Morning',
      skillTag: 'Discipline',
      defaultPoints: 10,
      icon: Icons.wb_sunny_rounded,
    ),
    TaskTemplate(
      title: 'Silent Prayer',
      description: 'Spend a moment in quiet reflection or prayer.',
      category: 'Morning',
      skillTag: 'Mindfulness',
      defaultPoints: 5,
      icon: Icons.self_improvement,
    ),
    TaskTemplate(
      title: 'Smile in the mirror',
      description: 'Look at yourself and give a big smile! You are awesome.',
      category: 'Morning',
      skillTag: 'Self-confidence',
      defaultPoints: 5,
      icon: Icons.face_retouching_natural,
    ),
    TaskTemplate(
      title: 'Make your bed',
      description: 'Straighten your sheets and fluff your pillows.',
      category: 'Morning',
      skillTag: 'Responsibility',
      defaultPoints: 15,
      requiresPhoto: true,
      icon: Icons.bed_rounded,
    ),
    TaskTemplate(
      title: 'Wear uniform neatly',
      description: 'Get dressed and ready for school.',
      category: 'Morning',
      skillTag: 'Self-care',
      defaultPoints: 10,
      requiresPhoto: true,
      icon: Icons.checkroom_rounded,
    ),
    TaskTemplate(
      title: 'Prepare school bag',
      description: 'Make sure all books and lunch are inside.',
      category: 'Morning',
      skillTag: 'Organization',
      defaultPoints: 10,
      requiresPhoto: true,
      icon: Icons.backpack_rounded,
    ),

    // After School
    TaskTemplate(
      title: 'Fold your uniform',
      description: 'Keep your clothes neat for the next day.',
      category: 'After School',
      skillTag: 'Responsibility',
      defaultPoints: 10,
      requiresPhoto: true,
      icon: Icons.dry_cleaning_rounded,
    ),
    TaskTemplate(
      title: 'Organize your desk',
      description: 'Clear the clutter from your study space.',
      category: 'After School',
      skillTag: 'Organization',
      defaultPoints: 15,
      requiresPhoto: true,
      icon: Icons.desktop_mac_rounded,
    ),
    TaskTemplate(
      title: 'Complete Homework',
      description: 'Finish your assignments with focus.',
      category: 'After School',
      skillTag: 'Self-learning',
      defaultPoints: 30,
      requiresPhoto: true,
      icon: Icons.edit_note_rounded,
    ),
    TaskTemplate(
      title: 'Read for 20 minutes',
      description: 'Explore a new world through a book.',
      category: 'After School',
      skillTag: 'Learning',
      defaultPoints: 20,
      icon: Icons.menu_book_rounded,
    ),

    // Night Routine
    TaskTemplate(
      title: 'Brush your teeth',
      description: 'Sparkling clean teeth before bed!',
      category: 'Night',
      skillTag: 'Hygiene',
      defaultPoints: 10,
      requiresPhoto: true,
      icon: Icons.cleaning_services_rounded,
    ),
    TaskTemplate(
      title: 'Iron your uniform',
      description: 'Get your clothes ready for tomorrow.',
      category: 'Night',
      skillTag: 'Self-reliance',
      defaultPoints: 20,
      requiresPhoto: true,
      icon: Icons.iron_rounded,
    ),
    TaskTemplate(
      title: 'Make tomorrow\'s plan',
      description: 'List your top 3 goals for the next day.',
      category: 'Night',
      skillTag: 'Time management',
      defaultPoints: 10,
      icon: Icons.event_note_rounded,
    ),
  ];
}
