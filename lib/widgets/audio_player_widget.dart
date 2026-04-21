import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String url; // can be local path or network url

  const AudioPlayerWidget({super.key, required this.url});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final player = AudioPlayer();
  bool isPlaying = false;

  Future<void> togglePlay() async {
    if (isPlaying) {
      await player.stop();
    } else {
      if (widget.url.startsWith("http")) {
        await player.play(UrlSource(widget.url));
      } else {
        await player.play(DeviceFileSource(widget.url));
      }
    }

    setState(() => isPlaying = !isPlaying);
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
          onPressed: togglePlay,
        ),
        const Text("Play Audio"),
      ],
    );
  }
}
