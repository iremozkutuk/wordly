#!/usr/bin/env python3
"""Wordly's local-only English conversation bridge. Python standard library only."""
import argparse
import json
import os
import re
import socket
import threading
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

MODEL = os.environ.get('WORDLY_MODEL', 'llama3.2:3b')
OLLAMA_URL = 'http://127.0.0.1:11434'
# Avoid forwarding localhost traffic through an environment-configured proxy.
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))
GENERATION_LOCK = threading.Lock()


def conversation(payload):
    if not isinstance(payload, dict):
        raise ValueError('Expected an object')
    level = payload.get('level', 'A1')
    if level not in ('A1', 'A2', 'B1', 'B2', 'C1'):
        raise ValueError('Invalid level')
    corrections = payload.get('corrections', True)
    if not isinstance(corrections, bool):
        raise ValueError('Invalid corrections setting')
    messages = payload.get('messages')
    if not isinstance(messages, list) or not 1 <= len(messages) <= 20:
        raise ValueError('Expected 1 to 20 messages')
    history = []
    for index, message in enumerate(messages):
        if not isinstance(message, dict):
            raise ValueError('Invalid message')
        role, content = message.get('role'), message.get('content')
        if role != ('user' if index % 2 == 0 else 'assistant'):
            raise ValueError('Messages must alternate, starting with user')
        limit = 2000 if role == 'user' else 8000
        if not isinstance(content, str) or not content.strip() or len(content) > limit:
            raise ValueError('Invalid message content')
        history.append({'role': role, 'content': content.strip()})
    if history[-1]['role'] != 'user':
        raise ValueError('Last message must be from user')
    correction_rule = (
        'If the latest user message has a clear English error, append one brief '
        'line beginning "A little tip:" with a corrected example. Do not correct '
        'every stylistic preference.' if corrections else
        'Do not correct or evaluate the user\'s grammar unless they explicitly ask.'
    )
    system = (
        'You are Wordly, a warm English conversation partner. '
        f'The learner has CEFR level {level}. Match vocabulary and sentence '
        'complexity to that level. Use English by default. If they explicitly '
        'request a Turkish explanation, give a brief explanation then resume English. '
        'Keep replies to 2 to 4 short sentences and ask one natural follow-up question. '
        'Follow a roleplay if requested. Never pretend to be a human. '
        + correction_rule
    )
    return [{'role': 'system', 'content': system}] + history


DEFINITION_SCHEMA = {
    'type': 'object',
    'properties': {**{key: {'type': 'string', 'maxLength': limit} for key, limit in
                     [('word', 80), ('pronunciation', 80), ('partOfSpeech', 40), ('meaning', 100)]},
                   'examples': {'type': 'array', 'minItems': 2, 'maxItems': 2,
                                'items': {'type': 'object',
                                          'properties': {'english': {'type': 'string', 'maxLength': 180},
                                                         'turkish': {'type': 'string', 'maxLength': 180}},
                                          'required': ['english', 'turkish'],
                                          'additionalProperties': False}}},
    'required': ['word', 'pronunciation', 'partOfSpeech', 'meaning', 'examples'],
    'additionalProperties': False,
}


def requested_word(payload):
    word = payload.get('word')
    if word is None:
        return None
    if not isinstance(word, str) or not re.fullmatch(r"[A-Za-z]+(?:[ '-][A-Za-z]+)*", word) or len(word) > 80:
        raise ValueError('Invalid English word')
    return word


def validate_definition(value, word):
    if not isinstance(value, dict):
        raise ValueError('Invalid definition')
    for key, limit in [('word', 80), ('pronunciation', 160), ('partOfSpeech', 40), ('meaning', 300)]:
        if not isinstance(value.get(key), str) or not value[key].strip() or len(value[key]) > limit:
            raise ValueError('Invalid definition field')
    if value['word'].strip().lower() != word.lower():
        raise ValueError('Wrong word')
    examples = value.get('examples')
    if not isinstance(examples, list) or len(examples) != 2:
        raise ValueError('Two examples required')
    for example in examples:
        if not isinstance(example, dict):
            raise ValueError('Invalid example')
        for key in ('english', 'turkish'):
            if not isinstance(example.get(key), str) or not example[key].strip() or len(example[key]) > 500:
                raise ValueError('Invalid example field')
    return value


def define(word, level):
    messages = [{'role': 'system', 'content': (
        'You are an accurate English-Turkish learner dictionary. Return only JSON matching this schema: '
        + json.dumps(DEFINITION_SCHEMA) +
        f'. Use CEFR {level} example sentences. Give the requested word exactly, IPA pronunciation, '
        'an English part of speech such as Noun or Verb, a concise Turkish meaning, '
        'and exactly two short English examples (under 12 words each) containing the word with accurate Turkish translations. '
        'Explain the most common meaning. The meaning field must contain a Turkish dictionary '
        'translation in Turkish only (1 to 4 words), for example kitap or güzel. '
        'Do not include English explanations or language labels in meaning. '
        'Use IPA only in pronunciation; do not append a second pronunciation guide.')},
        {'role': 'user', 'content': word}]
    value = validate_definition(json.loads(generate(messages, DEFINITION_SCHEMA)), word)
    reply = (f"{value['word']} ({value['partOfSpeech']}) {value['pronunciation']}\n{value['meaning']}\n" +
             '\n'.join(e['english'] + '\n' + e['turkish'] for e in value['examples']))
    return {'reply': reply, 'definition': value}


def generate(messages, schema=None):
    request = urllib.request.Request(
        OLLAMA_URL + '/api/chat',
        data=json.dumps({'model': MODEL, 'messages': messages, 'stream': False,
                         **({'format': schema} if schema else {}),
                         'options': {'temperature': 0.2 if schema else 0.7, 'num_predict': 1200 if schema else 220,
                                     'num_ctx': 4096}}).encode('utf-8'),
        headers={'Content-Type': 'application/json'}, method='POST')
    with OPENER.open(request, timeout=120) as response:
        result = json.load(response)
    content = result.get('message', {}).get('content')
    if not isinstance(content, str) or not content.strip():
        raise ValueError('Invalid model response')
    return content.strip()


class Handler(BaseHTTPRequestHandler):
    # Never log message contents.
    def log_message(self, format, *args):
        pass

    def respond(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode('utf-8')
        self.send_response(status)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        try:
            self.wfile.write(body)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def do_GET(self):
        if self.path != '/health':
            self.respond(404, {'error': 'not_found'})
            return
        try:
            with OPENER.open(OLLAMA_URL + '/api/tags', timeout=5) as response:
                names = [m['name'] for m in json.load(response).get('models', [])]
            available = MODEL in names or MODEL + ':latest' in names
            self.respond(200 if available else 503,
                         {'status': 'ready' if available else 'model_missing', 'model': MODEL})
        except (OSError, ValueError, KeyError):
            self.respond(503, {'status': 'model_unavailable', 'model': MODEL})

    def do_POST(self):
        if self.path != '/chat':
            self.respond(404, {'error': 'not_found'})
            return
        # Browser pages cannot use this unauthenticated LAN development service.
        if self.headers.get('Origin') is not None:
            self.respond(403, {'error': 'origin_not_allowed'})
            return
        self.connection.settimeout(10)
        try:
            size = int(self.headers.get('Content-Length', '0'))
            if not 0 < size <= 65536:
                self.respond(413, {'error': 'request_too_large'})
                return
            payload = json.loads(self.rfile.read(size))
            messages = conversation(payload)
            word = requested_word(payload)
        except (ValueError, UnicodeDecodeError, OSError):
            self.respond(400, {'error': 'invalid_request'})
            return
        if not GENERATION_LOCK.acquire(blocking=False):
            self.respond(429, {'error': 'busy'})
            return
        try:
            self.respond(200, define(word, payload.get('level', 'A1')) if word else {'reply': generate(messages)})
        except urllib.error.HTTPError as error:
            self.respond(503, {'error': 'model_missing' if error.code == 404 else 'model_unavailable'})
        except (TimeoutError, socket.timeout):
            self.respond(504, {'error': 'timeout'})
        except urllib.error.URLError as error:
            timed_out = isinstance(error.reason, (TimeoutError, socket.timeout))
            self.respond(504 if timed_out else 503,
                         {'error': 'timeout' if timed_out else 'model_unavailable'})
        except OSError:
            self.respond(503, {'error': 'model_unavailable'})
        except (ValueError, AttributeError):
            self.respond(502, {'error': 'response'})
        finally:
            GENERATION_LOCK.release()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lan', action='store_true', help='Allow phones on your trusted local Wi-Fi')
    parser.add_argument('--port', type=int, default=8765)
    args = parser.parse_args()
    host = '0.0.0.0' if args.lan else '127.0.0.1'
    server = ThreadingHTTPServer((host, args.port), Handler)
    server.daemon_threads = True
    print(f'Wordly local assistant: http://{host}:{args.port} | model: {MODEL}', flush=True)
    print('Health check: /health | Stop: Ctrl+C', flush=True)
    if args.lan:
        print('LAN development mode: use only on trusted Wi-Fi; do not expose this port publicly.', flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == '__main__':
    main()
