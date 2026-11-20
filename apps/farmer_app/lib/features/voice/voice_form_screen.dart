import 'package:flutter/material.dart';
import 'voice_api.dart';
import 'voice_controller.dart';
import 'voice_media.dart';

class VoiceFormScreen extends StatefulWidget {
  const VoiceFormScreen({super.key});
  @override
  State<VoiceFormScreen> createState() => _VoiceFormScreenState();
}

class _VoiceFormScreenState extends State<VoiceFormScreen>
    with WidgetsBindingObserver {
  late final VoiceController controller;
  late final DeviceVoiceMedia media;
  @override
  void initState() {
    super.initState();
    media = DeviceVoiceMedia();
    controller = VoiceController(DjangoVoiceApi(), media);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      controller.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  String t(String en, String hi, String mr) => switch (controller.language) {
    'hi-IN' => hi,
    'mr-IN' => mr,
    _ => en,
  };

  String fieldLabel(String field) => switch (field) {
    'name' => t('Name', 'नाम', 'नाव'),
    'age' => t('Age', 'उम्र', 'वय'),
    'mobile' => t('Mobile', 'मोबाइल', 'मोबाईल'),
    'email' => t('Email (optional)', 'ईमेल (वैकल्पिक)', 'ईमेल (ऐच्छिक)'),
    'city' => t('City / village', 'शहर / गाँव', 'शहर / गाव'),
    'address' => t('Address', 'पता', 'पत्ता'),
    'district' => t('District', 'जिला', 'जिल्हा'),
    'state' => t('State', 'राज्य', 'राज्य'),
    'pincode' => t('PIN code', 'पिन कोड', 'पिन कोड'),
    _ => field,
  };

  String phaseLabel(VoicePhase phase) => switch (phase) {
    VoicePhase.idle => t('Ready', 'तैयार', 'तयार'),
    VoicePhase.permission => t(
      'Allow microphone access',
      'माइक्रोफोन की अनुमति दें',
      'मायक्रोफोनला परवानगी द्या',
    ),
    VoicePhase.processing => t(
      'Processing',
      'प्रक्रिया जारी है',
      'प्रक्रिया सुरू आहे',
    ),
    VoicePhase.speaking => t(
      'Listen to the question',
      'प्रश्न सुनें',
      'प्रश्न ऐका',
    ),
    VoicePhase.preparing => t(
      'Checking background noise—stay quiet briefly',
      'शोर जाँच रहे हैं—थोड़ी देर शांत रहें',
      'आवाज तपासत आहोत—थोडा वेळ शांत राहा',
    ),
    VoicePhase.listening => t(
      'Listening — speak now',
      'सुन रहे हैं — अब बोलें',
      'ऐकत आहोत — आता बोला',
    ),
    VoicePhase.confirmation => t(
      'Review your details',
      'अपनी जानकारी जाँचें',
      'तुमची माहिती तपासा',
    ),
    VoicePhase.paused => t('Paused', 'रुका हुआ', 'थांबवले आहे'),
    VoicePhase.completed => t('Completed', 'पूर्ण', 'पूर्ण'),
    VoicePhase.stopped => t('Stopped', 'बंद', 'बंद'),
    VoicePhase.error => t(
      'Please try again',
      'फिर से कोशिश करें',
      'पुन्हा प्रयत्न करा',
    ),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(t('Voice Form', 'आवाज़ से फ़ॉर्म भरें', 'आवाजाने फॉर्म भरा')),
    ),
    body: SafeArea(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final p = controller.phase;
          final ready = [
            VoicePhase.idle,
            VoicePhase.error,
            VoicePhase.paused,
            VoicePhase.completed,
            VoicePhase.stopped,
          ].contains(p);
          final answers = controller.reply?['answers'] as Map? ?? {};
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                t(
                  'Personal details and address',
                  'व्यक्तिगत जानकारी और पता',
                  'वैयक्तिक माहिती आणि पत्ता',
                ),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                t(
                  'Answer in English, Hindi or Marathi. All fields except email are required. Review before submitting.',
                  'अंग्रेज़ी, हिंदी या मराठी में जवाब दें। ईमेल के अलावा सभी जानकारी आवश्यक है। जमा करने से पहले जाँचें।',
                  'इंग्रजी, हिंदी किंवा मराठीत उत्तर द्या. ईमेल वगळता सर्व माहिती आवश्यक आहे. सबमिट करण्यापूर्वी तपासा.',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButton<String>(
                value: controller.language,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'en-IN', child: Text('English')),
                  DropdownMenuItem(
                    value: 'hi-IN',
                    child: Text('à¤¹à¤¿à¤‚à¤¦à¥€'),
                  ),
                  DropdownMenuItem(
                    value: 'mr-IN',
                    child: Text('à¤®à¤°à¤¾à¤ à¥€'),
                  ),
                ],
                onChanged: ready
                    ? (v) => setState(() => controller.language = v!)
                    : null,
              ),
              const SizedBox(height: 24),
              Icon(
                p == VoicePhase.listening ? Icons.mic : Icons.volume_up,
                size: 64,
              ),
              Text(
                phaseLabel(p),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),
              if (p == VoicePhase.listening) ...[
                Text(
                  t(
                    'Speak now. Pause after your answer to send it.',
                    'अब बोलें। जवाब भेजने के लिए बोलने के बाद रुकें।',
                    'आता बोला. उत्तर पाठवण्यासाठी बोलून झाल्यावर थांबा.',
                  ),
                ),
                StreamBuilder<double>(
                  stream: media.levels,
                  initialData: 0,
                  builder: (context, snapshot) => LinearProgressIndicator(
                    value: snapshot.data ?? 0,
                    semanticsLabel: 'Microphone input level',
                  ),
                ),
                const Text(
                  'If this bar stays empty, check your selected microphone in Chrome.',
                ),
                const SizedBox(height: 16),
              ],
              Text(
                controller.reply?['question']?.toString() ??
                    'Tap Start to allow microphone access and begin.',
              ),
              if ((controller.reply?['transcript'] as String? ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    '${t('Heard', 'सुना गया', 'ऐकलेले उत्तर')}: ${controller.reply!['transcript']}',
                  ),
                ),
              if (controller.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    controller.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (p == VoicePhase.error)
                const Text(
                  'If a request timed out, wait three minutes before recovery. Recovery checks the saved state instead of sending your answer twice.',
                ),
              for (final entry in answers.entries)
                ListTile(
                  title: Text(fieldLabel(entry.key.toString())),
                  subtitle: Text(entry.value.toString()),
                ),
              if (p == VoicePhase.confirmation) ...[
                FilledButton(
                  onPressed: () => controller.confirm(),
                  child: Text(
                    t(
                      'Confirm and submit',
                      'पुष्टि करके जमा करें',
                      'खात्री करून सबमिट करा',
                    ),
                  ),
                ),
                for (final field in [
                  'name',
                  'age',
                  'mobile',
                  'email',
                  'city',
                  'address',
                  'district',
                  'state',
                  'pincode',
                ])
                  TextButton(
                    onPressed: () =>
                        controller.confirm(accepted: false, field: field),
                    child: Text(
                      '${t('Change', 'बदलें', 'बदला')}: ${fieldLabel(field)}',
                    ),
                  ),
              ],
              if (ready && p != VoicePhase.completed && p != VoicePhase.stopped)
                FilledButton(
                  onPressed: () => controller.start(),
                  child: Text(
                    p == VoicePhase.idle
                        ? t('Start / resume', 'शुरू करें', 'सुरू करा')
                        : t(
                            'Recover session',
                            'सत्र फिर शुरू करें',
                            'सत्र पुन्हा सुरू करा',
                          ),
                  ),
                ),
              if (p == VoicePhase.completed)
                const Text('Completed. Your form has been submitted.'),
              if (ready)
                TextButton(
                  onPressed: () => controller.start(fresh: true),
                  child: Text(
                    t(
                      'Start a new form',
                      'नया फ़ॉर्म शुरू करें',
                      'नवीन फॉर्म सुरू करा',
                    ),
                  ),
                ),
              if (!ready)
                TextButton(
                  onPressed: controller.pause,
                  child: Text(t('Pause', 'रोकें', 'थांबा')),
                ),
            ],
          );
        },
      ),
    ),
  );
}
