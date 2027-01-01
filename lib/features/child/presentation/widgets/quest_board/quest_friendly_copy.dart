import 'package:kiddo_shared/models/task.dart';

/// Kid-friendly display copy for a quest.
class QuestFriendlyCopyData {
  final String title;
  final String subtitle;

  const QuestFriendlyCopyData(this.title, this.subtitle);
}

/// Turns admin catalogue titles ("Brush teeth", "Routine task for Night") into
/// playful child-facing copy without changing the stored task fields.
class QuestFriendlyCopy {
  QuestFriendlyCopy._();

  static const Map<String, QuestFriendlyCopyData> _known = {
    'wake up on time': QuestFriendlyCopyData(
      'Rise and shine!',
      'Up and out of bed like a rocket.',
    ),
    'silent prayer': QuestFriendlyCopyData(
      'Quiet moment',
      'A little calm start to the day.',
    ),
    'smile in the mirror': QuestFriendlyCopyData(
      'Mirror smile',
      'Give yourself a giant smile!',
    ),
    'make your bed': QuestFriendlyCopyData(
      'Make your bed like a boss',
      'Smooth the sheets and fluff the pillows.',
    ),
    'wear uniform neatly': QuestFriendlyCopyData(
      'Uniform ready',
      'Get dressed smart and ready for school.',
    ),
    'personal hygiene': QuestFriendlyCopyData(
      'Fresh and clean',
      'Brush, wash and feel sparkling fresh.',
    ),
    'drink water': QuestFriendlyCopyData(
      'Hydration hero',
      'Grab a glass of water and gulp it down.',
    ),
    'exercise (10-20 min)': QuestFriendlyCopyData(
      'Move and groove',
      'Jump, stretch and play for 10-20 minutes.',
    ),
    'prepare school bag': QuestFriendlyCopyData(
      'Pack your adventure bag',
      'Books, lunch and water bottle — all in!',
    ),
    'wash hands': QuestFriendlyCopyData(
      'Super clean hands',
      'Wash away the germs!',
    ),
    'fold uniform': QuestFriendlyCopyData(
      'Neat and tidy uniform',
      'Fold your uniform for tomorrow.',
    ),
    'help parents': QuestFriendlyCopyData(
      'Family helper',
      'Lend a hand at home.',
    ),
    'revise lessons': QuestFriendlyCopyData(
      'Memory boost',
      'Look over what you learned today.',
    ),
    'organize desk': QuestFriendlyCopyData(
      'Desk rescue',
      'Clear the clutter from your desk.',
    ),
    'complete homework': QuestFriendlyCopyData(
      'Homework hero',
      'Finish your homework with focus.',
    ),
    'read for 20 mins': QuestFriendlyCopyData(
      'Book adventure',
      'Read for 20 minutes and explore a new world.',
    ),
    'avoid screen time': QuestFriendlyCopyData(
      'Unplug challenge',
      'Take a break from screens and do something fun.',
    ),
    'dinner with family': QuestFriendlyCopyData(
      'Family dinner time',
      'Sit together and share your day.',
    ),
    'brush teeth': QuestFriendlyCopyData(
      'Brush those pearly whites',
      'Two minutes of super sparkle!',
    ),
    'iron uniform': QuestFriendlyCopyData(
      'Smooth and sharp',
      'Get your uniform ready for tomorrow.',
    ),
    'make next day plan': QuestFriendlyCopyData(
      'Plan tomorrow',
      'Pick your top 3 goals for tomorrow.',
    ),
    'pray before sleep': QuestFriendlyCopyData(
      'Goodnight calm',
      'A quiet moment before bed.',
    ),
    'sleep before 10 pm': QuestFriendlyCopyData(
      'Sleepy time',
      'Lights out before 10 PM.',
    ),
  };

  static QuestFriendlyCopyData forTask(Task task) {
    final key = task.title.trim().toLowerCase();
    final known = _known[key];
    if (known != null) return known;

    final rawDescription = task.description.trim();
    if (rawDescription.isNotEmpty &&
        !rawDescription.toLowerCase().startsWith('routine task for')) {
      return QuestFriendlyCopyData(task.title.trim(), rawDescription);
    }

    final category = task.category.trim().toLowerCase();
    String fallback;
    if (category.contains('morning')) {
      fallback = 'A bright start to your day!';
    } else if (category.contains('after school')) {
      fallback = 'Power up after school!';
    } else if (category.contains('night')) {
      fallback = 'Wind down for a cozy night.';
    } else if (category.contains('school')) {
      fallback = 'Show what you know!';
    } else {
      fallback = 'A small quest, a big win!';
    }
    final title = task.title.trim();
    return QuestFriendlyCopyData(title.isEmpty ? 'Quest' : title, fallback);
  }
}
