---
layout: home

hero:
  name: discord_bot_sdk
  text: Discord bot SDK for Dart
  tagline: A pure-Dart toolkit for Discord REST API v10 and Gateway v10.
  actions:
    - theme: brand
      text: Get started
      link: /guide/getting-started
    - theme: alt
      text: API reference
      link: /api/

features:
  - title: Pure Dart 3.5+
    details: Dart-only package surface with null-safe models and explicit JSON adapters.
  - title: Gateway v10 Resume and heartbeat
    details: Gateway connection primitives for HELLO, heartbeat, Identify, Ready, and session Resume.
  - title: Server-learned rate limits
    details: REST scheduling learns bucket hashes and separates major resource keys; confirmed 429s are requeued.
  - title: Type-safe models and commands
    details: Snowflake-backed core models and a typed surface for command registration and Gateway Interactions.
---

::: info Current release status
This site documents the Dart package's current public facade. Some low-level
Gateway and test-seam types are not exported; the reference calls those
limitations out rather than presenting internal APIs as supported.
:::

## Start here

- [Install and run a bot](/guide/getting-started)
- [Browse the exported API](/api/)

All Dart examples use the supported SDK import:

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';
```
