import 'package:chat/data/services/chat_api_service.dart';
import 'package:chat/domain/models/call_entry.dart';
import 'package:chat/domain/models/chat_thread.dart';
import 'package:chat/domain/models/contact.dart';
import 'package:chat/domain/models/group.dart';
import 'package:chat/domain/models/media_item.dart';

/// Single source of truth for the chat data (threads, groups, calls, contacts
/// and shared media).
///
/// Every `seed*` getter returns bundled demo data synchronously so the UI (and
/// the screenshot test) always renders content without a backend. The `fetch*`
/// methods show the real async path backed by the HTTP service and fall back to
/// the seed when offline.
class ChatRepository {
  ChatRepository({required ChatApiService api}) : _api = api;

  final ChatApiService _api;

  /// Underlying HTTP service, exposed for real backend wiring.
  ChatApiService get api => _api;

  // ---------------------------------------------------------------------------
  // Conversation threads
  // ---------------------------------------------------------------------------

  /// Synchronous demo data — always available, no network required.
  List<ChatThread> seed() => <ChatThread>[
        ChatThread(
          id: '1',
          name: 'Mariana Alves',
          lastMessage: 'Perfeito! Te encontro às 19h então',
          time: '09:42',
          unreadCount: 2,
          isOnline: true,
          isPinned: true,
          messages: const <Message>[
            Message(
              id: 'm1',
              text: 'Oi! Tudo bem?',
              fromMe: false,
              time: '09:30',
              day: 'Hoje',
            ),
            Message(
              id: 'm2',
              text: 'Tudo ótimo! E com você?',
              fromMe: true,
              time: '09:31',
              status: MessageStatus.read,
              day: 'Hoje',
            ),
            Message(
              id: 'm3',
              text: 'Também! Vamos marcar aquele café hoje?',
              fromMe: false,
              time: '09:40',
              day: 'Hoje',
            ),
            Message(
              id: 'm4',
              kind: MessageKind.image,
              text: '',
              attachmentLabel: 'Cafeteria Central',
              attachmentMeta: 'Localização',
              fromMe: false,
              time: '09:40',
              day: 'Hoje',
            ),
            Message(
              id: 'm5',
              text: 'Bora! Pode ser às 19h?',
              fromMe: true,
              time: '09:41',
              status: MessageStatus.read,
              day: 'Hoje',
            ),
            Message(
              id: 'm6',
              text: 'Perfeito! Te encontro às 19h então',
              fromMe: false,
              time: '09:42',
              day: 'Hoje',
            ),
          ],
        ),
        ChatThread(
          id: '2',
          name: 'Rafael Costa',
          lastMessage: 'Você: já enviei o relatório por e-mail',
          time: '08:57',
          isOnline: true,
          lastStatus: MessageStatus.read,
          messages: const <Message>[
            Message(
              id: 'm1',
              text: 'Conseguiu terminar o relatório?',
              fromMe: false,
              time: '08:50',
              day: 'Hoje',
            ),
            Message(
              id: 'm2',
              kind: MessageKind.file,
              text: '',
              attachmentLabel: 'Relatorio-Q2.pdf',
              attachmentMeta: '2,4 MB',
              fromMe: true,
              time: '08:56',
              status: MessageStatus.read,
              day: 'Hoje',
            ),
            Message(
              id: 'm3',
              text: 'já enviei o relatório por e-mail',
              fromMe: true,
              time: '08:57',
              status: MessageStatus.delivered,
              day: 'Hoje',
            ),
          ],
        ),
        ChatThread(
          id: '3',
          name: 'Equipe Design',
          lastMessage: 'Bruno: subi os protótipos no Figma',
          time: '08:15',
          unreadCount: 5,
          messages: const <Message>[
            Message(
              id: 'm1',
              text: 'Pessoal, revisão hoje às 14h',
              fromMe: false,
              time: '08:05',
              day: 'Hoje',
            ),
            Message(
              id: 'm2',
              text: 'subi os protótipos no Figma',
              fromMe: false,
              time: '08:15',
              day: 'Hoje',
            ),
          ],
        ),
        ChatThread(
          id: '4',
          name: 'Juliana Ribeiro',
          lastMessage: 'Obrigada pela ajuda de ontem!',
          time: 'Ontem',
          isOnline: true,
          messages: const <Message>[
            Message(
              id: 'm1',
              text: 'Obrigada pela ajuda de ontem!',
              fromMe: false,
              time: 'Ontem',
              day: 'Ontem',
            ),
          ],
        ),
        ChatThread(
          id: '5',
          name: 'Pedro Henrique',
          lastMessage: 'Vou conferir e te retorno ainda hoje',
          time: 'Ontem',
          unreadCount: 1,
          isMuted: true,
          messages: const <Message>[
            Message(
              id: 'm1',
              text: 'Vou conferir e te retorno ainda hoje',
              fromMe: false,
              time: 'Ontem',
              day: 'Ontem',
            ),
          ],
        ),
        ChatThread(
          id: '6',
          name: 'Camila Souza',
          lastMessage: 'Adorei a ideia, vamos nessa',
          time: 'Ter',
          messages: const <Message>[
            Message(
              id: 'm1',
              text: 'Adorei a ideia, vamos nessa',
              fromMe: false,
              time: 'Ter',
              day: 'Terça',
            ),
          ],
        ),
        ChatThread(
          id: '7',
          name: 'Lucas Fernandes',
          lastMessage: 'Você: valeu, abraço!',
          time: 'Seg',
          isMuted: true,
          lastStatus: MessageStatus.delivered,
          messages: const <Message>[
            Message(
              id: 'm1',
              text: 'valeu, abraço!',
              fromMe: true,
              time: 'Seg',
              status: MessageStatus.delivered,
              day: 'Segunda',
            ),
          ],
        ),
      ];

  /// Real async path: fetch from the API and map to domain models.
  Future<List<ChatThread>> fetch() async {
    try {
      final models = await _api.fetchThreads();
      return models.map((e) => e.toDomain()).toList();
    } catch (_) {
      return seed();
    }
  }

  /// Look up a single thread by id (used by the conversation route).
  ChatThread? threadById(String id) {
    for (final thread in seed()) {
      if (thread.id == id) return thread;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Contacts (address book + profile)
  // ---------------------------------------------------------------------------

  List<Contact> seedContacts() => const <Contact>[
        Contact(
          id: '1',
          name: 'Mariana Alves',
          phone: '+55 11 98765-4321',
          about: 'Disponível',
          isOnline: true,
        ),
        Contact(
          id: '6',
          name: 'Camila Souza',
          phone: '+55 21 99120-7788',
          about: 'Em uma reunião',
          lastSeen: 'há 2 h',
        ),
        Contact(
          id: '4',
          name: 'Juliana Ribeiro',
          phone: '+55 31 98800-1122',
          about: 'Correndo atrás dos sonhos',
          isOnline: true,
        ),
        Contact(
          id: '5',
          name: 'Pedro Henrique',
          phone: '+55 41 99777-3300',
          about: 'Só o que for necessário',
          lastSeen: 'há 15 min',
        ),
        Contact(
          id: '2',
          name: 'Rafael Costa',
          phone: '+55 11 99654-2010',
          about: 'Trabalho, café e código',
          isOnline: true,
        ),
        Contact(
          id: '8',
          name: 'Beatriz Lima',
          phone: '+55 19 98123-4455',
          about: 'Viajando pelo mundo',
          lastSeen: 'há 1 dia',
        ),
        Contact(
          id: '7',
          name: 'Lucas Fernandes',
          phone: '+55 51 99333-6677',
          about: 'Ocupado',
          lastSeen: 'ontem',
        ),
        Contact(
          id: '9',
          name: 'Gabriel Martins',
          phone: '+55 61 98444-9900',
          about: 'Bora resolver',
          lastSeen: 'há 30 min',
        ),
        Contact(
          id: '10',
          name: 'Helena Rocha',
          phone: '+55 71 99001-2233',
          about: 'A vida é agora',
          isOnline: true,
        ),
      ];

  Future<List<Contact>> fetchContacts() async {
    try {
      final models = await _api.fetchContacts();
      return models.map((e) => e.toDomain()).toList();
    } catch (_) {
      return seedContacts();
    }
  }

  /// Resolve profile info for a thread/contact id (falls back to the thread name).
  Contact contactById(String id) {
    for (final contact in seedContacts()) {
      if (contact.id == id) return contact;
    }
    final thread = threadById(id);
    return Contact(
      id: id,
      name: thread?.name ?? 'Contato',
      phone: '+55 11 90000-0000',
      about: 'Disponível',
      isOnline: thread?.isOnline ?? false,
    );
  }

  // ---------------------------------------------------------------------------
  // Groups
  // ---------------------------------------------------------------------------

  List<Group> seedGroups() => const <Group>[
        Group(
          id: 'g1',
          name: 'Equipe Design',
          members: <String>['Bruno Dias', 'Ana Paula', 'Rafael Costa'],
          lastSender: 'Bruno',
          lastMessage: 'subi os protótipos no Figma',
          time: '08:15',
          unreadCount: 5,
          memberCount: 6,
        ),
        Group(
          id: 'g2',
          name: 'Família',
          members: <String>['Mãe', 'Papai', 'Vovó', 'Tio Sérgio'],
          lastSender: 'Mãe',
          lastMessage: 'Almoço de domingo tá confirmado?',
          time: '11:20',
          unreadCount: 3,
          memberCount: 8,
        ),
        Group(
          id: 'g3',
          name: 'Futebol de Quinta',
          members: <String>['Léo', 'Diego', 'Marcão'],
          lastSender: 'Diego',
          lastMessage: 'Confirmados 9, faltam 2 pra fechar',
          time: 'Ontem',
          memberCount: 14,
        ),
        Group(
          id: 'g4',
          name: 'Projeto Aurora',
          members: <String>['Camila Souza', 'Gabriel Martins', 'Helena Rocha'],
          lastSender: 'Você',
          lastMessage: 'Fechamos o escopo da sprint',
          time: 'Ontem',
          memberCount: 5,
        ),
        Group(
          id: 'g5',
          name: 'Viagem Chile 2026',
          members: <String>['Beatriz Lima', 'Pedro Henrique', 'Juliana Ribeiro'],
          lastSender: 'Beatriz',
          lastMessage: 'Achei passagens ótimas pra janeiro',
          time: 'Seg',
          unreadCount: 12,
          memberCount: 7,
        ),
        Group(
          id: 'g6',
          name: 'Condomínio Bloco B',
          members: <String>['Síndico', 'Dona Rita', 'Sr. Antônio'],
          lastSender: 'Síndico',
          lastMessage: 'Assembleia marcada para sábado',
          time: 'Dom',
          memberCount: 32,
        ),
      ];

  Future<List<Group>> fetchGroups() async {
    try {
      final models = await _api.fetchGroups();
      return models.map((e) => e.toDomain()).toList();
    } catch (_) {
      return seedGroups();
    }
  }

  // ---------------------------------------------------------------------------
  // Calls
  // ---------------------------------------------------------------------------

  List<CallEntry> seedCalls() => const <CallEntry>[
        CallEntry(
          id: 'c1',
          name: 'Mariana Alves',
          direction: CallDirection.incoming,
          time: 'Hoje, 09:12',
          isVideo: true,
        ),
        CallEntry(
          id: 'c2',
          name: 'Rafael Costa',
          direction: CallDirection.outgoing,
          time: 'Hoje, 08:40',
        ),
        CallEntry(
          id: 'c3',
          name: 'Pedro Henrique',
          direction: CallDirection.missed,
          time: 'Hoje, 07:55',
          count: 2,
        ),
        CallEntry(
          id: 'c4',
          name: 'Juliana Ribeiro',
          direction: CallDirection.incoming,
          time: 'Ontem, 21:30',
        ),
        CallEntry(
          id: 'c5',
          name: 'Camila Souza',
          direction: CallDirection.outgoing,
          time: 'Ontem, 18:02',
          isVideo: true,
        ),
        CallEntry(
          id: 'c6',
          name: 'Gabriel Martins',
          direction: CallDirection.missed,
          time: 'Ontem, 14:19',
        ),
        CallEntry(
          id: 'c7',
          name: 'Beatriz Lima',
          direction: CallDirection.outgoing,
          time: 'Ter, 12:47',
          count: 3,
        ),
        CallEntry(
          id: 'c8',
          name: 'Lucas Fernandes',
          direction: CallDirection.incoming,
          time: 'Seg, 20:10',
        ),
        CallEntry(
          id: 'c9',
          name: 'Helena Rocha',
          direction: CallDirection.missed,
          time: 'Seg, 09:33',
          isVideo: true,
        ),
      ];

  Future<List<CallEntry>> fetchCalls() async {
    try {
      final models = await _api.fetchCalls();
      return models.map((e) => e.toDomain()).toList();
    } catch (_) {
      return seedCalls();
    }
  }

  // ---------------------------------------------------------------------------
  // Shared media / gallery
  // ---------------------------------------------------------------------------

  List<MediaItem> seedMedia() => const <MediaItem>[
        MediaItem(id: 'p1', kind: MediaKind.photo, label: 'IMG_2043', meta: 'Hoje'),
        MediaItem(id: 'p2', kind: MediaKind.video, label: 'Praia', meta: '0:42'),
        MediaItem(id: 'p3', kind: MediaKind.photo, label: 'IMG_2044', meta: 'Hoje'),
        MediaItem(id: 'p4', kind: MediaKind.photo, label: 'Pôr do sol', meta: 'Ontem'),
        MediaItem(
          id: 'p5',
          kind: MediaKind.document,
          label: 'Proposta.pdf',
          meta: '1,2 MB',
        ),
        MediaItem(id: 'p6', kind: MediaKind.photo, label: 'Reunião', meta: 'Ontem'),
        MediaItem(id: 'p7', kind: MediaKind.video, label: 'Demo App', meta: '2:15'),
        MediaItem(id: 'p8', kind: MediaKind.photo, label: 'IMG_1990', meta: 'Ter'),
        MediaItem(
          id: 'p9',
          kind: MediaKind.audio,
          label: 'Áudio',
          meta: '1:08',
        ),
        MediaItem(id: 'p10', kind: MediaKind.photo, label: 'Cardápio', meta: 'Ter'),
        MediaItem(
          id: 'p11',
          kind: MediaKind.link,
          label: 'figma.com',
          meta: 'Protótipo',
        ),
        MediaItem(id: 'p12', kind: MediaKind.photo, label: 'IMG_1975', meta: 'Seg'),
      ];

  Future<List<MediaItem>> fetchMedia() async {
    try {
      final models = await _api.fetchMedia();
      return models.map((e) => e.toDomain()).toList();
    } catch (_) {
      return seedMedia();
    }
  }

  /// Small preview of shared media used on the contact profile screen.
  List<MediaItem> sharedMedia() =>
      seedMedia().where((m) => m.kind != MediaKind.link).take(6).toList();
}
