import 'package:flutter/material.dart';

const cream = Color(0xfffaf5e3);
const ink = Color(0xff111219);
const red = Color(0xfffa3839);
const mint = Color(0xff55ead2);
const yellow = Color(0xfff6df59);
const line = Color(0xffdbe1ec);
const body = TextStyle(color: Color(0xff494957), height: 1.5);
const bold = TextStyle(color: ink, fontWeight: FontWeight.w900,
    fontSize: 20, letterSpacing: -.65);

void main() => runApp(const ChaosClub());

class ChaosClub extends StatelessWidget {
  const ChaosClub({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Chaos Club',
    theme: ThemeData(
      scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(seedColor: red, primary: red),
    ),
    home: const HomePage(),
  );
}

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) => Text.rich(
    const TextSpan(text: 'chaos', children: [
      TextSpan(text: 'club', style: TextStyle(color: red)),
    ]), style: bold.copyWith(fontSize: 24, letterSpacing: -1.2),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final names = <String>[];
  final field = TextEditingController();
  final focus = FocusNode();
  int rounds = 5;
  String? error;

  @override
  void dispose() {
    field.dispose();
    focus.dispose();
    super.dispose();
  }

  void addName() {
    final name = field.text.trim();
    if (name.isEmpty || names.length >= 8) return;
    if (names.any((n) => n.toLowerCase() == name.toLowerCase())) {
      setState(() => error = 'Use a different name for each player.');
      return;
    }
    setState(() {
      names.add(name);
      field.clear();
      error = null;
    });
    if (names.length < 8) focus.requestFocus();
  }

  void start() {
    focus.unfocus();
    final order = List<String>.of(names)..shuffle();
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Handoff(players: order, rounds: rounds),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ready = names.length >= 2;
    final full = names.length == 8;
    final heading = bold.copyWith(fontSize: 46, height: .99, letterSpacing: -2);
    return Scaffold(
      body: SafeArea(child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Logo(),
            const SizedBox(height: 32),
            const Text('ONE PHONE. ZERO SITTING STILL.',
              style: TextStyle(fontWeight: FontWeight.w800, color: red,
                letterSpacing: 1.3, fontSize: 14)),
            const SizedBox(height: 12),
            Text.rich(TextSpan(text: 'Get up.\nGet silly.\n', children: [
              TextSpan(text: 'Together.', style: heading.copyWith(color: red)),
            ]), style: heading),
            const SizedBox(height: 14),
            Text('One player acts out a secret physical challenge. Everyone else shouts their guesses.',
              style: body.copyWith(fontSize: 16)),
            const SizedBox(height: 16),
            const GameArt(),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.circular(28), border: Border.all(color: line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Expanded(child: Text("Who's playing?", style: bold)),
                  Text('${names.length}/8', style: body.copyWith(fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: TextField(
                    controller: field, focusNode: focus, enabled: !full,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() => error = null),
                    onEditingComplete: addName,
                    decoration: InputDecoration(
                      hintText: full ? 'Game full' : 'Add a name',
                      filled: true, fillColor: cream,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: ink, width: 2)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  )),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Add player',
                    style: IconButton.styleFrom(backgroundColor: ink,
                      disabledBackgroundColor: Colors.black26, disabledForegroundColor: Colors.white,
                      minimumSize: const Size.square(48)),
                    onPressed: full || field.text.trim().isEmpty ? null : addName,
                    icon: const Icon(Icons.add),
                  ),
                ]),
                if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
                if (names.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    for (final name in names) Chip(
                      label: Text(name, overflow: TextOverflow.ellipsis),
                      labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      backgroundColor: red, side: BorderSide.none, shape: const StadiumBorder(),
                      deleteIcon: const Icon(Icons.close, color: Colors.white, size: 16),
                      deleteButtonTooltipMessage: 'Remove $name',
                      onDeleted: () => setState(() {
                        names.remove(name);
                        error = null;
                      }),
                    ),
                  ]),
                ],
                const SizedBox(height: 12),
                Text('Add 2–8 players. Names stay on this phone for this game.',
                    style: body.copyWith(fontSize: 12)),
              ]),
            ),
            const SizedBox(height: 26),
            const Text('How many rounds?', style: bold),
            const SizedBox(height: 14),
            Row(children: [
              for (final count in [3, 5, 7, 10]) ...[
                if (count != 3) const SizedBox(width: 8),
                Expanded(child: Semantics(selected: rounds == count,
                  child: ClubButton(active: rounds == count,
                    onTap: () => setState(() => rounds = count), label: '$count'))),
              ],
            ]),
            const SizedBox(height: 14),
            Row(children: [
              const Icon(Icons.people_outline, size: 17),
              const SizedBox(width: 6),
              Expanded(child: Text('Everyone performs once per round'
                '${names.isEmpty ? '.' : ' · ${names.length * rounds} performances total.'}',
                style: body)),
            ]),
            const SizedBox(height: 32),
            ClubButton(label: ready ? 'Shuffle & start' : 'Add at least 2 players',
              icon: Icons.shuffle, onTap: ready ? start : null),
            const SizedBox(height: 20),
            Text('Make a little space. Move safely. Stop if anything hurts.',
              textAlign: TextAlign.center, style: body.copyWith(fontSize: 12)),
          ]),
        )),
      )),
    );
  }
}

class ClubButton extends StatelessWidget {
  const ClubButton({super.key, required this.label, required this.onTap,
    this.active = true, this.icon});
  final String label;
  final VoidCallback? onTap;
  final bool active;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? .4 : 1,
    child: DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26),
        boxShadow: active ? const [BoxShadow(color: ink, offset: Offset(0, 5))] : null),
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: active ? red : Colors.white,
          foregroundColor: active ? Colors.white : ink,
          disabledBackgroundColor: red, disabledForegroundColor: Colors.white,
          side: BorderSide(color: active ? ink : line, width: 2),
          minimumSize: const Size(0, 54), padding: const EdgeInsets.all(8),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ]),
      ),
    ),
  );
}

class GameArt extends StatelessWidget {
  const GameArt({super.key});

  Widget badge(IconData icon, Color color, double size, double angle) =>
    Transform.rotate(angle: angle, child: Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color, border: Border.all(color: ink, width: 2),
        borderRadius: BorderRadius.circular(size * .45),
        boxShadow: size > 80 ? const [BoxShadow(color: ink, offset: Offset(0, 5))] : null),
      child: Icon(icon, size: size * .47, color: color == red ? Colors.white : ink),
    ));

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(width: 260, height: 146, child: Stack(children: [
      Positioned(left: 74, top: 16, child: badge(Icons.accessibility_new, red, 112, 0)),
      Positioned(left: 2, top: 20, child: badge(Icons.flutter_dash, yellow, 56, -.18)),
      Positioned(right: 2, top: 8, child: badge(Icons.smart_toy_outlined, mint, 56, .19)),
      Positioned(right: 22, bottom: 8, child: badge(Icons.fitness_center, Colors.white, 48, 0)),
    ])),
  ));
}

// First handoff only. The secret challenge screen comes next.
class Handoff extends StatelessWidget {
  const Handoff({super.key, required this.players, required this.rounds});
  final List<String> players;
  final int rounds;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Logo(), backgroundColor: cream,
      actions: [Padding(padding: const EdgeInsets.only(right: 16),
        child: Text('Round 1 of $rounds'))]),
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircleAvatar(radius: 46, backgroundColor: yellow,
          child: Icon(Icons.visibility_off_outlined, color: ink, size: 42)),
        const SizedBox(height: 28),
        Text('PERFORMANCE 1 OF ${players.length}', style: body),
        const SizedBox(height: 12),
        Text('Pass to ${players.first}', textAlign: TextAlign.center,
          style: bold.copyWith(fontSize: 34)),
        const SizedBox(height: 12),
        Text('Only ${players.first} should look at the next screen.\nEveryone else, eyes away!',
          textAlign: TextAlign.center, style: body),
        const SizedBox(height: 24),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to setup')),
      ]),
    ))),
  );
}
