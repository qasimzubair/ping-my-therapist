import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Abstraction over the chat LLM backend so Moody can run on more than one
/// provider without changing its safety pipeline.
///
/// A provider only describes *how* to reach a model (endpoint, model id, auth,
/// request body). All crisis detection, scope checking and safe-fallback logic
/// stays in `MoodyChatbotService`, so swapping providers cannot weaken those
/// guarantees. Every provider is expected to expose an OpenAI-compatible
/// `/chat/completions` endpoint that returns `choices[0].message.content`.
///
/// Select the active provider with `LLM_PROVIDER` in `.env`:
///   groq (default) | nvidia_nim | fine_tuned
abstract class LlmProvider {
  const LlmProvider();

  /// Stable identifier used by [resolve] and in error messages.
  String get id;

  /// OpenAI-compatible chat-completions endpoint.
  String get apiUrl;

  /// Model identifier sent in the request body.
  String get model;

  /// Name of the `.env` variable holding this provider's API key.
  String get apiKeyEnv;

  /// Returns a human-readable configuration error, or `null` when the provider
  /// is ready. [apiKey] is the trimmed value of [apiKeyEnv].
  String? configIssue(String apiKey);

  /// Request headers. Default is OpenAI-style bearer auth.
  Map<String, String> authHeaders(String apiKey) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $apiKey',
  };

  /// Full JSON request body. [messages] is the chat transcript (system first);
  /// [scopeReplySchema] is the strict schema for the `{scope, reply}` contract,
  /// used by providers that support structured output.
  Map<String, dynamic> buildBody(
    List<Map<String, String>> messages,
    Map<String, dynamic> scopeReplySchema,
  );

  /// Chooses the provider from `LLM_PROVIDER` in `.env`. Defaults to Groq for
  /// any unset or unrecognised value so the proven path is never bypassed by a
  /// typo.
  static LlmProvider resolve() {
    final name = (dotenv.env['LLM_PROVIDER'] ?? '').trim().toLowerCase();
    switch (name) {
      case 'nvidia':
      case 'nvidia_nim':
      case 'nim':
        return const NvidiaNimProvider();
      case 'fine_tuned':
      case 'finetuned':
      case 'custom':
        return const FineTunedProvider();
      case 'groq':
      case '':
      default:
        return const GroqProvider();
    }
  }
}

/// Default provider. Groq hosts an OpenAI-compatible endpoint with reliable
/// strict `json_schema` structured output, which the scope-safety check relies
/// on.
class GroqProvider extends LlmProvider {
  const GroqProvider();

  @override
  String get id => 'groq';

  @override
  String get apiUrl => 'https://api.groq.com/openai/v1/chat/completions';

  @override
  String get model => 'openai/gpt-oss-20b';

  @override
  String get apiKeyEnv => 'GROQ_API_KEY';

  @override
  String? configIssue(String apiKey) => apiKey.isEmpty
      ? 'Groq API key not configured. Add GROQ_API_KEY to your .env file.'
      : null;

  @override
  Map<String, dynamic> buildBody(
    List<Map<String, String>> messages,
    Map<String, dynamic> scopeReplySchema,
  ) => {
    'model': model,
    'messages': messages,
    'max_completion_tokens': 512,
    'reasoning_effort': 'low',
    'temperature': 0.3,
    'top_p': 0.9,
    'response_format': {
      'type': 'json_schema',
      'json_schema': {
        'name': 'moody_scope_reply',
        'strict': true,
        'schema': scopeReplySchema,
      },
    },
  };
}

/// NVIDIA NIM provider using the free `nemotron-3.5-lightning-30b-a3b` endpoint
/// (fastest of the featured models, sized right for short companion replies).
///
/// NIM's strict `json_schema` support varies by model, so this uses JSON mode
/// (`json_object`) plus the in-prompt JSON contract. If the model still returns
/// malformed JSON, `MoodyChatbotService` discards it and shows a safe fallback,
/// so scope-safety holds either way.
class NvidiaNimProvider extends LlmProvider {
  const NvidiaNimProvider();

  @override
  String get id => 'nvidia_nim';

  @override
  String get apiUrl => 'https://integrate.api.nvidia.com/v1/chat/completions';

  @override
  String get model => 'nemotron-3.5-lightning-30b-a3b';

  @override
  String get apiKeyEnv => 'NVIDIA_API_KEY';

  @override
  String? configIssue(String apiKey) => apiKey.isEmpty
      ? 'NVIDIA NIM API key not configured. Add NVIDIA_API_KEY to your .env file.'
      : null;

  @override
  Map<String, dynamic> buildBody(
    List<Map<String, String>> messages,
    Map<String, dynamic> scopeReplySchema,
  ) => {
    'model': model,
    'messages': messages,
    'max_tokens': 512,
    'temperature': 0.3,
    'top_p': 0.9,
    'response_format': {'type': 'json_object'},
  };
}

/// Placeholder for a future fine-tuned model.
///
/// This is the attach point: set `LLM_PROVIDER=fine_tuned` and fill
/// `FINETUNED_API_URL`, `FINETUNED_MODEL` and `FINETUNED_API_KEY` in `.env`
/// (plus `FINETUNED_STRICT_JSON=true` if the deployment supports strict
/// `json_schema`) to route Moody through a real fine-tuned deployment. The
/// endpoint must be OpenAI-compatible. Until it is configured, this reports a
/// clear configuration error rather than failing silently.
class FineTunedProvider extends LlmProvider {
  const FineTunedProvider();

  @override
  String get id => 'fine_tuned';

  @override
  String get apiUrl => (dotenv.env['FINETUNED_API_URL'] ?? '').trim();

  @override
  String get model => (dotenv.env['FINETUNED_MODEL'] ?? '').trim();

  @override
  String get apiKeyEnv => 'FINETUNED_API_KEY';

  bool get _strictJson =>
      (dotenv.env['FINETUNED_STRICT_JSON'] ?? '').trim().toLowerCase() ==
      'true';

  @override
  String? configIssue(String apiKey) {
    final missing = <String>[
      if (apiUrl.isEmpty) 'FINETUNED_API_URL',
      if (model.isEmpty) 'FINETUNED_MODEL',
      if (apiKey.isEmpty) 'FINETUNED_API_KEY',
    ];
    if (missing.isEmpty) return null;
    return 'Fine-tuned model not configured. Set ${missing.join(', ')} in your '
        '.env file, or set LLM_PROVIDER=groq to use the default provider.';
  }

  @override
  Map<String, dynamic> buildBody(
    List<Map<String, String>> messages,
    Map<String, dynamic> scopeReplySchema,
  ) => {
    'model': model,
    'messages': messages,
    'max_tokens': 512,
    'temperature': 0.3,
    'top_p': 0.9,
    'response_format': _strictJson
        ? {
            'type': 'json_schema',
            'json_schema': {
              'name': 'moody_scope_reply',
              'strict': true,
              'schema': scopeReplySchema,
            },
          }
        : {'type': 'json_object'},
  };
}
