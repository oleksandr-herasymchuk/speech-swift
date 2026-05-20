// swift-tools-version: 5.10
import PackageDescription

// EchoMail compat fork — `echomail-compat` branch.
//
// This Package.swift is intentionally trimmed from the upstream
// `soniqo/speech-swift` manifest to expose only the products EchoMail
// actually consumes. Source folders for the dropped targets remain on disk
// so upstream merges from `main` don't create phantom delete-conflicts;
// SPM will print a "found unhandled source files" warning for each — that's
// expected. See FORK_NOTES.md for the merge / re-add workflow.
//
// What's kept:
//   • AudioCommon          — shared protocols, audio I/O, HuggingFace downloader
//   • ParakeetStreamingASR — streaming ASR with EOU detection (CoreML)
//   • KokoroTTS            — Kokoro 82M neural TTS (CoreML) — re-added for
//     EchoMail feature 005; uses only AudioCommon + CoreML + NaturalLanguage,
//     no MLX.
//
// What's gone (vs. upstream):
//   • All MLX-using targets (Qwen3ASR/TTS, CosyVoiceTTS, PersonaPlex,
//     SpeechVAD, SpeechEnhancement, SourceSeparation, VibeVoiceTTS,
//     OmnilingualASR, Qwen3Chat, MADLADTranslation, MLXCommon)
//   • Other ASR/TTS targets we don't link (ParakeetASR batch,
//     NemotronStreamingASR, Qwen3TTSCoreML, SpeechWakeWord, SpeechCore,
//     SpeechUI)
//   • Executables (AudioCLI, AudioServer + their CLIs)
//   • External deps no longer needed: mlx-swift, swift-argument-parser,
//     hummingbird, hummingbird-websocket
//
// Remaining external dep: swift-transformers — range loosened to
// `1.0.0..<2.0.0` so it co-resolves with mlx-swift-examples 2.29.x in
// EchoMail (which transitively pins `1.0.0..<1.1.0`). The Hub APIs
// AudioCommon uses (`HubApi(downloadBase:)`, `Hub.Repo(id:)`,
// `hub.snapshot(from:matching:progressHandler:)`) are present unchanged
// since 1.0.0, so this loosening is API-safe.
//
// Adding a model back: re-add the `.target(...)` and matching
// `.library(...)` here, and re-add any external deps it pulls in. If the
// new target uses MLX, you'll also need to re-add `mlx-swift` (and likely
// loosen its range the same way as `swift-transformers`). See FORK_NOTES.md.

let package = Package(
    name: "Qwen3Speech",
    platforms: [
        .macOS("15.0"),
        .iOS("18.0")
    ],
    products: [
        .library(
            name: "AudioCommon",
            targets: ["AudioCommon"]
        ),
        .library(
            name: "ParakeetStreamingASR",
            targets: ["ParakeetStreamingASR"]
        ),
        .library(
            name: "KokoroTTS",
            targets: ["KokoroTTS"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/huggingface/swift-transformers", "1.0.0"..<"2.0.0")
    ],
    targets: [
        .target(
            name: "AudioCommon",
            dependencies: [
                .product(name: "Hub", package: "swift-transformers")
            ]
        ),
        .target(
            name: "ParakeetStreamingASR",
            dependencies: [
                "AudioCommon"
            ]
        ),
        .target(
            name: "KokoroTTS",
            dependencies: [
                "AudioCommon"
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "AudioCommonTests",
            dependencies: [
                "AudioCommon"
            ]
        ),
        .testTarget(
            name: "ParakeetStreamingASRTests",
            dependencies: ["ParakeetStreamingASR", "AudioCommon"],
            resources: [
                .copy("Resources/test_audio.wav")
            ]
        )
    ]
)
