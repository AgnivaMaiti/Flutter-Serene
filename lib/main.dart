import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MindfulAIApp());
}

class MindfulAIApp extends StatelessWidget {
  const MindfulAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Serene — Mental Health',
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: Colors.grey[50],
        fontFamily: 'Roboto',
      ),
      home: RootScreen(),
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  _RootScreenState createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;
  final backend = MockBackend();

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _pages.addAll([
      HomePage(backend: backend, onNavigateToAssistant: _goToAssistant),
      ExercisesPage(backend: backend),
      AssistantPage(backend: backend),
      JournalPage(backend: backend),
    ]);
  }

  void _goToAssistant() {
    setState(() => _index = 2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.shade200))),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    active: _index == 0,
                    onTap: () => setState(() => _index = 0)),
                _NavItem(
                    icon: Icons.self_improvement_rounded,
                    label: 'Exercises',
                    active: _index == 1,
                    onTap: () => setState(() => _index = 1)),
                _NavItem(
                    icon: Icons.chat_bubble_rounded,
                    label: 'Assistant',
                    active: _index == 2,
                    onTap: () => setState(() => _index = 2)),
                _NavItem(
                    icon: Icons.book_rounded,
                    label: 'Journal',
                    active: _index == 3,
                    onTap: () => setState(() => _index = 3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.active,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final color = active ? Theme.of(context).colorScheme.primary : Colors.grey;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(color: color, fontSize: 12, height: 1)),
        ],
      ),
    );
  }
}

class MockBackend {
  final List<JournalEntry> _journal = [];
  final List<String> _positive = [
    'good',
    'great',
    'happy',
    'joy',
    'calm',
    'content',
    'grateful',
    'hope'
  ];
  final List<String> _negative = [
    'sad',
    'angry',
    'depressed',
    'anxious',
    'lonely',
    'tired',
    'stressed',
    'overwhelmed',
    'bad'
  ];

  void saveJournal(JournalEntry e) {
    _journal.insert(0, e.copyWith(id: DateTime.now().millisecondsSinceEpoch));
  }

  List<JournalEntry> listJournal() => List.unmodifiable(_journal);

  MoodAnalysis analyzeMood(String text) {
    final lower = text.toLowerCase();
    int score = 0;
    for (var p in _positive) {
      if (lower.contains(p)) score++;
    }
    for (var n in _negative) {
      if (lower.contains(n)) score--;
    }
    String tone;
    if (score > 0) {
      tone = 'positive';
    } else if (score < 0) tone = 'negative';
    else tone = 'neutral';
    List<String> suggestions = [];
    if (tone == 'negative') {
      suggestions = ['Breathing Exercise', '5-4-3-2-1 Grounding', 'Short Journal'];
    } else if (tone == 'positive') {
      suggestions = ['Gratitude Journal', 'Gentle Stretch'];
    } else {
      suggestions = ['Breathing Exercise', 'Body Scan'];
    }
    return MoodAnalysis(score: score, tone: tone, suggestions: suggestions);
  }
  Future<String> assistantResponse(String prompt) async {
    await Future.delayed(Duration(milliseconds: 300));
    final p = prompt.toLowerCase();
    if (p.contains('i feel') || p.contains('i am')) {
      return _reflectiveResponse(prompt);
    }
    if (p.contains('help') || p.contains('overwhel')) {
      return 'I hear you — feeling overwhelmed can be heavy. Can we try a 2-minute breathing exercise together?';
    }
    if (p.contains('suggest') || p.contains('exercise')) {
      final r = ['breathing exercise', '5-4-3-2-1 grounding', 'short journaling'];
      return 'You might try: ${r.join(', ')}. Which would you like to try now?';
    }
    final fallback = [
      'That sounds important. Can you say more?',
      'I\'m listening. What happened just before this feeling?',
      'Thanks for sharing that. How long have you felt this way?'
    ];
    return (fallback..shuffle()).first;
  }

  String _reflectiveResponse(String prompt) {
    final lower = prompt.toLowerCase();
    final feelIndex = lower.indexOf('i feel');
    final iamIndex = lower.indexOf('i am');
    String feeling = '';
    if (feelIndex >= 0) {
      feeling = prompt.substring(feelIndex + 6).split(RegExp(r'[.,!?]')).first.trim();
    } else if (iamIndex >= 0) {
      feeling = prompt.substring(iamIndex + 4).split(RegExp(r'[.,!?]')).first.trim();
    }
    if (feeling.isNotEmpty && feeling.length < 30) {
      return 'You said you feel "$feeling". That sounds meaningful — can you tell me what made you feel that way?';
    }
    return 'It sounds like you\'re describing your experience. Would you like to try a grounding technique or journal about it?';
  }
}

class MoodAnalysis {
  final int score;
  final String tone;
  final List<String> suggestions;
  MoodAnalysis({required this.score, required this.tone, required this.suggestions});
}

class JournalEntry {
  final int? id;
  final String title;
  final String body;
  final DateTime created;

  JournalEntry({this.id, required this.title, required this.body, DateTime? created})
      : created = created ?? DateTime.now();

  JournalEntry copyWith({int? id, String? title, String? body, DateTime? created}) {
    return JournalEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      created: created ?? this.created,
    );
  }
}

class HomePage extends StatefulWidget {
  final MockBackend backend;
  final VoidCallback onNavigateToAssistant;
  const HomePage({super.key, required this.backend, required this.onNavigateToAssistant});
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double _moodSlider = 5;
  String _quickNote = '';
  MoodAnalysis? _analysis;
  bool _analysing = false;

  void _analyze() {
    setState(() => _analysing = true);
    final text = _quickNote.isNotEmpty ? _quickNote : (_moodSlider >= 6 ? 'feeling good' : 'feeling low');
    final a = widget.backend.analyzeMood(text);
    Future.delayed(Duration(milliseconds: 350), () {
      setState(() {
        _analysis = a;
        _analysing = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _greetingMessage();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TopCard(greeting: greeting, onStartAssistant: widget.onNavigateToAssistant),
            SizedBox(height: 16),
            Text('Quick mood check', style: Theme.of(context).textTheme.titleSmall),
            SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.mood, color: Colors.teal),
                        SizedBox(width: 8),
                        Expanded(child: Text('How are you feeling right now?', style: TextStyle(fontWeight: FontWeight.w600))),
                        Text('${_moodSlider.toInt()}/10', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                    Slider(
                      min: 0,
                      max: 10,
                      divisions: 10,
                      value: _moodSlider,
                      onChanged: (v) => setState(() => _moodSlider = v),
                    ),
                    TextField(
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Optional: add a quick note (e.g. "anxious after call")',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                      ),
                      onChanged: (s) => _quickNote = s,
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                              onPressed: _analysing ? null : _analyze,
                              icon: _analysing ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(Icons.analytics),
                              label: Text('Analyze mood')),
                        ),
                        SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _quickNote = '';
                              _analysis = null;
                              _moodSlider = 5;
                            });
                          },
                          icon: Icon(Icons.refresh),
                          label: Text('Reset'),
                        )
                      ],
                    ),
                    if (_analysis != null) ...[
                      Divider(),
                      Row(
                        children: [
                          Icon(_analysis!.tone == 'positive' ? Icons.emoji_emotions : (_analysis!.tone == 'negative' ? Icons.sentiment_dissatisfied : Icons.sentiment_neutral)),
                          SizedBox(width: 8),
                          Text('Tone: ${_analysis!.tone.toUpperCase()}',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Spacer(),
                          Text('Score ${_analysis!.score}'),
                        ],
                      ),
                      SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          children: _analysis!.suggestions
                              .map((s) => ActionChip(
                                    label: Text(s),
                                    onPressed: () {
                                      showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                                title: Text('Start "$s"?'),
                                                content: Text('Open Exercises page to try "$s".'),
                                                actions: [
                                                  TextButton(onPressed: () => Navigator.pop(context), child: Text('Not now')),
                                                  TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                                                                              },
                                                      child: Text('Open Exercises'))
                                                ],
                                              ));
                                    },
                                  ))
                              .toList(),
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ),
            SizedBox(height: 12),
            Text('Quick actions', style: Theme.of(context).textTheme.titleSmall),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child: _ActionCard(
                  icon: Icons.self_improvement,
                  label: 'Breathing',
                  color: Colors.teal.shade50,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BreathingExercisePage())),
                )),
                SizedBox(width: 12),
                Expanded(
                    child: _ActionCard(
                  icon: Icons.chat_bubble,
                  label: 'Talk to assistant',
                  color: Colors.purple.shade50,
                  onTap: widget.onNavigateToAssistant,
                )),
              ],
            ),
            SizedBox(height: 12),
            Expanded(child: Align(alignment: Alignment.center, child: Text('You’re doing something good just by checking in — nice work.', style: TextStyle(color: Colors.grey[700])))),
          ],
        ),
      ),
    );
  }

  String _greetingMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning — breathe in, gently.';
    if (hour < 18) return 'Good afternoon — how are you?';
    return 'Good evening — wind down softly.';
  }
}

class _TopCard extends StatelessWidget {
  final String greeting;
  final VoidCallback onStartAssistant;
  const _TopCard({required this.greeting, required this.onStartAssistant});
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.spa_rounded, size: 28, color: Colors.teal.shade900),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(greeting, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 6),
              Text('Small practices build calm. Try a 2-minute breathing exercise.', style: TextStyle(color: Colors.grey[700], fontSize: 13)),
            ]),
          ),
          ElevatedButton(
            onPressed: onStartAssistant,
            style: ElevatedButton.styleFrom(shape: StadiumBorder()),
            child: Text('Talk'),
          )
        ]),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 86,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(children: [
            CircleAvatar(backgroundColor: Colors.grey.shade800, child: Icon(icon, color: Colors.white)),
            SizedBox(width: 12),
            Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.bold))),
            Icon(Icons.chevron_right)
          ]),
        ),
      ),
    );
  }
}

class ExercisesPage extends StatelessWidget {
  final MockBackend backend;
  const ExercisesPage({super.key, required this.backend});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Exercises', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                _ExerciseTile(
                  title: 'Breathing — 2 minutes',
                  subtitle: 'Calm breathing with gentle circle animation.',
                  leading: Icons.air,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BreathingExercisePage())),
                ),
                _ExerciseTile(
                  title: '5-4-3-2-1 Grounding',
                  subtitle: 'A quick grounding technique to anchor your senses.',
                  leading: Icons.filter_5,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => GroundingExercisePage())),
                ),
                _ExerciseTile(
                  title: 'Body scan — 5 minutes',
                  subtitle: 'Short guided body awareness.',
                  leading: Icons.self_improvement,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BodyScanPage())),
                ),
                _ExerciseTile(
                  title: 'Gratitude micro-journal',
                  subtitle: 'Write 3 things you’re grateful for.',
                  leading: Icons.book,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MiniGratitudePage(backend: backend))),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData leading;
  final VoidCallback onTap;
  const _ExerciseTile({required this.title, required this.subtitle, required this.leading, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(backgroundColor: Colors.teal.shade100, child: Icon(leading, color: Colors.teal.shade900)),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.chevron_right),
      ),
    );
  }
}

class AssistantPage extends StatefulWidget {
  final MockBackend backend;
  const AssistantPage({super.key, required this.backend});
  @override
  _AssistantPageState createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final _controller = TextEditingController();
  final List<_ChatBubble> _messages = [];
  bool _sending = false;

  void _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.insert(0, _ChatBubble(text: text, fromUser: true));
      _sending = true;
      _controller.clear();
    });
    final response = await widget.backend.assistantResponse(text);
    setState(() {
      _messages.insert(0, _ChatBubble(text: response, fromUser: false));
      _sending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
          child: Row(children: [
            CircleAvatar(backgroundColor: Colors.teal.shade100, child: Icon(Icons.support_agent, color: Colors.teal.shade900)),
            SizedBox(width: 12),
            Expanded(child: Text('Assistant — I\'m here to listen', style: TextStyle(fontWeight: FontWeight.bold))),
            IconButton(onPressed: () => _quickPrompt('I feel anxious'), icon: Icon(Icons.sentiment_dissatisfied)),
            IconButton(onPressed: () => _quickPrompt('I need help'), icon: Icon(Icons.help_outline)),
          ]),
        ),
        Divider(height: 1),
        Expanded(
          child: _messages.isEmpty
              ? Center(child: Text('Start a conversation — say how you feel, or ask for an exercise.'))
              : ListView.builder(
                  reverse: true,
                  padding: EdgeInsets.all(18),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) => _ChatBubbleWidget(bubble: _messages[i])),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Say something (e.g. "I feel stressed")',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  isDense: true,
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            SizedBox(width: 8),
            FloatingActionButton(
              mini: true,
              onPressed: _sending ? null : _send,
              child: _sending ? CircularProgressIndicator(color: Colors.white) : Icon(Icons.send),
            )
          ]),
        )
      ]),
    );
  }

  void _quickPrompt(String p) {
    _controller.text = p;
    _send();
  }
}

class _ChatBubble {
  final String text;
  final bool fromUser;
  _ChatBubble({required this.text, required this.fromUser});
}

class _ChatBubbleWidget extends StatelessWidget {
  final _ChatBubble bubble;
  const _ChatBubbleWidget({required this.bubble});
  @override
  Widget build(BuildContext context) {
    final isUser = bubble.fromUser;
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final color = isUser ? Colors.teal : Colors.grey.shade200;
    final textColor = isUser ? Colors.white : Colors.black87;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: align, children: [
        Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
          child: Text(bubble.text, style: TextStyle(color: textColor)),
        )
      ]),
    );
  }
}

class JournalPage extends StatefulWidget {
  final MockBackend backend;
  const JournalPage({super.key, required this.backend});
  @override
  _JournalPageState createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  List<JournalEntry> get entries => widget.backend.listJournal();
  late MockBackend widgetBackend;
  @override
  void initState() {
    super.initState();
    widgetBackend = widget.backend;
  }

  void _openNewEntry() async {
    final res = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => JournalEditorPage()));
    if (res is JournalEntry) {
      widgetBackend.saveJournal(res);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = entries;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Journal', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? Center(child: Text('No entries yet. Try a quick gratitude note or write about how you feel.'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final e = list[i];
                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          onTap: () => showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                    title: Text(e.title),
                                    content: SingleChildScrollView(child: Text(e.body)),
                                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Close'))],
                                  )),
                          title: Text(e.title),
                          subtitle: Text(e.created.toLocal().toString().split('.')[0]),
                          trailing: Icon(Icons.chevron_right),
                        ),
                      );
                    }),
          ),
          SizedBox(height: 12),
          ElevatedButton.icon(onPressed: _openNewEntry, icon: Icon(Icons.add), label: Text('New Entry')),
        ]),
      ),
    );
  }
}

class JournalEditorPage extends StatefulWidget {
  const JournalEditorPage({super.key});

  @override
  _JournalEditorPageState createState() => _JournalEditorPageState();
}

class _JournalEditorPageState extends State<JournalEditorPage> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _body = TextEditingController();

  void _save() {
    final t = _title.text.trim();
    final b = _body.text.trim();
    if (t.isEmpty && b.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final entry = JournalEntry(title: t.isEmpty ? 'Untitled' : t, body: b);
    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Journal Entry'),
        actions: [TextButton(onPressed: _save, child: Text('Save', style: TextStyle(color: Colors.white)))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(children: [
          TextField(controller: _title, decoration: InputDecoration(hintText: 'Title', border: OutlineInputBorder())),
          SizedBox(height: 12),
          Expanded(child: TextField(controller: _body, maxLines: null, expands: true, decoration: InputDecoration(hintText: 'Write how you feel...', border: OutlineInputBorder()))),
        ]),
      ),
    );
  }
}

class BreathingExercisePage extends StatefulWidget {
  const BreathingExercisePage({super.key});

  @override
  _BreathingExercisePageState createState() => _BreathingExercisePageState();
}

class _BreathingExercisePageState extends State<BreathingExercisePage> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  int _seconds = 120;
  Timer? _timer;
  bool _running = false;
  int _phaseSeconds = 0;
  String _phase = 'Ready';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: Duration(seconds: 4));
    _anim = Tween<double>(begin: 0.7, end: 1.2).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _ctrl.reverse();
      } else if (s == AnimationStatus.dismissed) _ctrl.forward();
    });
  }

  void _start() {
    if (_running) return;
    setState(() {
      _running = true;
      _seconds = 120;
      _phase = 'Breathe In';
    });
    _ctrl.forward();
    _phaseSeconds = 4;
    _timer = Timer.periodic(Duration(seconds: 1), (t) {
      setState(() {
        _seconds--;
        _phaseSeconds--;
        if (_phaseSeconds <= 0) {
          if (_phase == 'Breathe In') {
            _phase = 'Hold';
            _phaseSeconds = 2;
          } else if (_phase == 'Hold') {
            _phase = 'Breathe Out';
            _phaseSeconds = 6;
          } else if (_phase == 'Breathe Out') {
            _phase = 'Hold';
            _phaseSeconds = 2;
          } else {
            _phase = 'Breathe In';
            _phaseSeconds = 4;
          }
        }
        if (_seconds <= 0) {
          _stop();
        }
      });
    });
  }

  void _stop() {
    _timer?.cancel();
    _ctrl.stop();
    setState(() {
      _running = false;
      _phase = 'Done';
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = Duration(seconds: _seconds);
    final str = '${remaining.inMinutes.remainder(60).toString().padLeft(2,'0')}:${(remaining.inSeconds.remainder(60)).toString().padLeft(2,'0')}';
    return Scaffold(
      appBar: AppBar(title: Text('Breathing Exercise')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        child: Column(children: [
          Text('Follow the circle — breathe with it', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 24),
          Expanded(
            child: Center(
              child: AnimatedBuilder(
                animation: _anim,
                builder: (_, __) {
                  return Transform.scale(
                      scale: _anim.value,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(colors: [Colors.teal.shade300, Colors.teal.shade100]),
                          boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.2), blurRadius: 20)],
                        ),
                        child: Center(child: Text(_phase, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
                      ));
                },
              ),
            ),
          ),
          SizedBox(height: 12),
          Text('Time left: $str', style: TextStyle(fontSize: 16)),
          SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: ElevatedButton.icon(
                    onPressed: _running ? null : _start,
                    icon: Icon(Icons.play_arrow),
                    label: Text('Start 2 min'))),
            SizedBox(width: 10),
            OutlinedButton.icon(onPressed: _running ? _stop : null, icon: Icon(Icons.stop), label: Text('Stop'))
          ])
        ]),
      ),
    );
  }
}

class GroundingExercisePage extends StatefulWidget {
  const GroundingExercisePage({super.key});

  @override
  _GroundingExercisePageState createState() => _GroundingExercisePageState();
}

class _GroundingExercisePageState extends State<GroundingExercisePage> {
  final List<String> _prompts = [
    'Name 5 things you can see.',
    'Name 4 things you can feel (texture).',
    'Name 3 things you can hear.',
    'Name 2 things you can smell (or liked smells).',
    'Name 1 thing you can taste (or want to taste).'
  ];
  int _index = 0;

  void _next() {
    setState(() {
      if (_index < _prompts.length - 1) {
        _index++;
      } else {
        _index = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('5-4-3-2-1 Grounding')),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(children: [
          SizedBox(height: 12),
          Text(_prompts[_index], style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          Text('Take your time and name items out loud or in your head. This anchors attention to the present.'),
          Spacer(),
          ElevatedButton(onPressed: _next, child: Text(_index < _prompts.length - 1 ? 'Next' : 'Start Over'))
        ]),
      ),
    );
  }
}

class BodyScanPage extends StatefulWidget {
  const BodyScanPage({super.key});

  @override
  _BodyScanPageState createState() => _BodyScanPageState();
}

class _BodyScanPageState extends State<BodyScanPage> {
  final List<String> _stages = [
    'Focus on your feet. Notice sensations.',
    'Move attention to your calves and knees.',
    'Now your thighs and hips.',
    'Notice your lower back and belly.',
    'Bring awareness to chest and shoulders.',
    'Relax your neck and jaw.',
    'Soften your eyes and forehead.',
    'Take a full, gentle breath and relax.'
  ];
  int _i = 0;

  void _next() {
    setState(() {
      if (_i < _stages.length - 1) {
        _i++;
      } else {
        _i = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Body Scan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(children: [
          SizedBox(height: 12),
          Text('Body Scan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Text(_stages[_i], style: TextStyle(fontSize: 18)),
            ),
          ),
          Spacer(),
          ElevatedButton(onPressed: _next, child: Text(_i < _stages.length - 1 ? 'Next' : 'Restart'))
        ]),
      ),
    );
  }
}

class MiniGratitudePage extends StatefulWidget {
  final MockBackend backend;
  const MiniGratitudePage({super.key, required this.backend});
  @override
  _MiniGratitudePageState createState() => _MiniGratitudePageState();
}

class _MiniGratitudePageState extends State<MiniGratitudePage> {
  final List<TextEditingController> _items = List.generate(3, (_) => TextEditingController());

  void _save() {
    final entries = _items.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Write at least one thing.')));
      return;
    }
    final body = entries.map((e) => '- $e').join('\n');
    final journal = JournalEntry(title: 'Gratitude', body: body);
    widget.backend.saveJournal(journal);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    for (var c in _items) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gratitude Micro-Journal'),
        actions: [TextButton(onPressed: _save, child: Text('Save', style: TextStyle(color: Colors.white)))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(children: [
          Text('Write 3 things you\'re grateful for', style: TextStyle(fontSize: 16)),
          SizedBox(height: 12),
          ...List.generate(3, (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextField(controller: _items[i], decoration: InputDecoration(hintText: 'Grateful for...', border: OutlineInputBorder())),
              )),
        ]),
      ),
    );
  }
}
