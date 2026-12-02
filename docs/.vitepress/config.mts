import { defineConfig } from 'vitepress'

export default defineConfig({
  title: 'discord_bot_sdk',
  description: 'A pure-Dart Discord bot SDK for REST API v10 and Gateway v10.',
  themeConfig: {
    nav: [
      { text: 'Guide', link: '/guide/getting-started' },
      { text: 'API Reference', link: '/api/' },
    ],
    search: {
      provider: 'local',
    },
    sidebar: [
      {
        text: 'Guide',
        items: [
          { text: 'Getting started', link: '/guide/getting-started' },
          { text: 'Gateway and intents', link: '/guide/gateway-and-intents' },
          { text: 'Events and streams', link: '/guide/events-and-streams' },
          { text: 'Messages and embeds', link: '/guide/messages-and-embeds' },
          { text: 'Slash commands', link: '/guide/slash-commands' },
          { text: 'Interactions', link: '/guide/interactions' },
          { text: 'Rate limits and errors', link: '/guide/rate-limits-and-errors' },
          { text: 'Testing and limitations', link: '/guide/testing-and-limitations' },
        ],
      },
      {
        text: 'API Reference',
        items: [
          { text: 'Overview and exports', link: '/api/' },
          { text: 'Client and REST', link: '/api/client' },
          { text: 'Gateway', link: '/api/gateway' },
          { text: 'Events', link: '/api/events' },
          { text: 'Models and payloads', link: '/api/models' },
          { text: 'Interactions and commands', link: '/api/interactions' },
          { text: 'Exceptions and logging', link: '/api/exceptions-and-logging' },
        ],
      },
    ],
  },
})
