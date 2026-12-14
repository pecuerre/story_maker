Rails.application.routes.draw do
  # Only the three actions the sign-in flow has: a form, a submit, and a sign-out.
  # `resource :session` on its own also advertises `show`, `edit`, and `update`,
  # none of which exists — a route whose action is missing answers 404 rather than
  # anything a reader could have meant.
  resource :session, only: %i[ new create destroy ]
  # A password reset is a form, a submit, and a token-addressed form pair. `index`
  # and `show` would be a list of every outstanding token and a page reading one,
  # which is not a thing this application offers; `destroy` would revoke a reset
  # without a session to revoke it against.
  resources :passwords, param: :token, only: %i[ new create edit update ]
  # Platform settings are not universe-scoped: a theme belongs to the browser,
  # so the page is reachable before a universe is chosen and by a guest.
  resource :settings, only: %i[ show update ]

  # A story-interchange import creates one Universe and replaces the one its
  # source directory names, so it is platform administration rather than a page
  # inside a universe. `show` previews a folder under the configured import root;
  # `create` is the destructive write; a run's own page, after the redirect, names
  # every source item the write reported instead of taking. Neither action takes a
  # path from the browser.
  resource :import, only: %i[ show create ], controller: "story_interchange_imports"
  get "import/runs/:id", to: "story_interchange_imports#result", as: :story_interchange_run

  # What happened to you while you were elsewhere, and the one page that lists it.
  # Also not universe-scoped, and deliberately so: a notification carries its own
  # universe's slug in its payload, so the navbar can show a reader something from
  # a universe they are not currently inside, and a bell scoped to one universe
  # could not answer for the others.
  #
  # `read` and `read_all` are POSTs rather than a PATCH because they are the only
  # two writes here and neither is idempotent in the sense a `PATCH` claims to be:
  # marking one notification read twice is not an error but it is not the same
  # request either, and a GET that marked a row read would let a link, a prefetch,
  # or a crawler silently answer a bell on the reader's behalf.
  resources :notifications, only: %i[ index ] do
    post :read, on: :member
    post :read_all, on: :collection
  end

  resources :universes, param: :universe_slug, path: "u"

  # The top-bar search. It is a read with no page of its own per resource, so it
  # is a `get` rather than a `resources` collection: a route advertising actions
  # that do not exist is exactly the known-quirk this avoids. The platform form
  # is the default, and the nested one keeps a universe-scoped search inside the
  # universe's own URL, where the shared universe callbacks resolve and
  # authorize the scope.
  get "search", to: "searches#show", as: :search

  scope "u/:universe_slug", as: :universe do
    get "search", to: "searches#show", as: :search

    # A stored photo is fetched through this application rather than from an
    # Active Storage blob URL, because that URL is a signed bearer credential
    # instead of an access check. The route sits inside the Universe scope so the
    # shared authorization answers for the read like it does for every page.
    get "photos/:id", to: "photos#show", as: :photo

    # Deleting a universe for good is its own page rather than a row action: the
    # reader has to be told exactly what is lost and type the name back. `show`
    # is that page; `destroy` is the one irreversible write. Owner-only — see
    # `UniverseAuthorization`.
    resource :purge, only: %i[ show destroy ], controller: "universe_purges"

    resources :stories, path: "s" do
      # Seeding a Story's starting shape is one HTML mutation rather than a
      # record of its own: the catalogue is code-owned, and applying an entry
      # creates ordinary Sections and Scenes.
      post :apply_structure, on: :member
      # A Section is created and edited through the JSON modal on the Sections
      # workspace, so it has the same five actions as the other content models and
      # no `new`/`edit` page — see the Characters resource below.
      resources :sections, only: %i[ index show create update destroy ]
      resources :plots, only: %i[ index show create update destroy ]
      resources :scene_status_labels, only: %i[ index show create update destroy ]
      resources :section_tags, only: %i[ index show create update destroy ]
      resources :scene_tags, only: %i[ index show create update destroy ]
      resources :scenes do
        patch :move, on: :member
        # Collection action: the Section workspace submits the chosen scene and
        # the chosen group together, so grouping needs no client-side scripting.
        patch :group, on: :collection
        # Elements live under Scene Details rather than on a page of their own,
        # so this collection only mutates. Their dialogue speakers travel in the
        # same payload; there is no separate speaker route.
        resources :scene_elements, path: "elements", only: %i[ create update destroy ] do
          patch :move, on: :member
          # A turn is a component of its Element, never addressed on its own URL,
          # so it is nested one level deeper than the Element itself.
          resources :scene_dialogue_turns, path: "dialogue_turns", only: %i[ create update destroy ] do
            patch :move, on: :member
          end
        end
        # The Events tab is the Scene's own ordered list of depicted Events. A
        # Scene may link several, each with an author's free-text role, so the
        # links are their own records with their own read page and JSON mutations.
        resources :scene_events, path: "events", only: %i[ index create update destroy ] do
          patch :move, on: :member
        end
        # The Characters tab is its own canonical page. Only the role is editable
        # afterwards: a link is added, given a role, or removed.
        resources :scene_characters, path: "characters", only: %i[ index create update destroy ]
        # Items and Locations follow the same read-page/JSON-mutation contract.
        # The Locations tab is plural because a Scene may use any number of them.
        resources :scene_items, path: "items", only: %i[ index create update destroy ]
        resources :scene_locations, path: "locations", only: %i[ index create update destroy ]
        # The Tropes tab lists the annotations this Scene carries. The catalogue
        # itself is code-owned, so there is no record to create: each mutation
        # assigns, annotates, or removes one catalogue reference.
        resources :scene_tropes, path: "tropes", only: %i[ index create update destroy ]
      end
      # A read-only comparison of this Story's narrative order with the Universe
      # Timeline. It has no record of its own, so it is a singular resource with
      # only a `show`, and it is signed-in only (the controller deliberately does
      # not opt out of `require_authentication`).
      resource :narrative_order, only: :show
      # The Story-wide appearance grid: one row per Character, one column per
      # Scene, with recorded presence and prose mentions as separate layers. It
      # has no record of its own and no mutation route, so it is a singular
      # resource with only a `show`.
      resource :appearances, only: :show, controller: "appearances"
      # The Story-wide Scene matrix: one row per Scene and one column per fact
      # already stored on it. Like the appearance grid it has no record of its
      # own and no mutation route, so it is a singular resource with only a
      # `show`.
      resource :scene_matrix, only: :show
      # The Story-wide Scene planning board: every Section as a column plus the
      # ungrouped scenes. It is the same kind of read as the matrix — no record,
      # no mutation route — so it is a singular resource with only a `show`.
      resource :scene_board, only: :show
      # The export surface: one options page and the printable manuscript it
      # opens. Both are reads of the Story, so they are guest-readable like the
      # Story page itself. A second output format adds one `get` beside
      # `manuscript` rather than a route per scope. The manuscript is its own
      # controller so the shared authorization sees a `show` and grants the same
      # read the Story page grants, without teaching that policy this feature.
      resource :export, only: :show, controller: "story_exports"
      get "export/manuscript", to: "story_manuscripts#show", as: :export_manuscript
      get "export/interchange", to: "story_interchange_exports#show", as: :export_interchange
    end
    get "tags", to: "tags#index", as: :tags
    resources :item_tags, only: %i[ index show create update destroy ]
    # The four modal-edited content models below all have the same five actions:
    # `index`/`show` are the two reads, and create/update/destroy are the JSON
    # mutations the workspace's modal issues. There is deliberately no `new` or
    # `edit` page for any of them — the modal holds the form — so advertising
    # those routes would answer a request with a missing-template error rather
    # than with anything. `new` used to exist here as a bare `@record` builder
    # with no template; the `parent_id` it read is still accepted by `create`.
    resources :items, only: %i[ index show create update destroy ]
    # Canon rules are world-building records with an optional story owner, so they
    # live beside the shared records rather than under a story: `/u/:slug/canon`
    # lists every rule in the universe, and a row says whether the universe or
    # one story owns it.
    resources :canon_rules, path: "canon", only: %i[ index show create update destroy ]
    resources :location_tags, only: %i[ index show create update destroy ]
    resources :locations, only: %i[ index show create update destroy ]
    resources :routes, only: %i[ index show create update destroy ]
    resources :character_tags, only: %i[ index show create update destroy ]
    resources :characters, only: %i[ index show create update destroy ]
    # The Characters workspace's third tab. It is a read of the whole Universe
    # rather than a record of its own, so it is a singular resource with only a
    # `show`: no create, update, or destroy route exists for a derived graph.
    resource :character_network, only: :show, path: "network", controller: "character_networks"
    resources :faction_tags, only: %i[ index show create update destroy ]
    resources :factions, only: %i[ index show create update destroy ]
    resources :faction_relationships, only: %i[ index show create update destroy ]
    resources :relation_tags, only: %i[ index show create update destroy ]
    # Relations and Ownerships are link records between two entities; they have a
    # read-only details page but no separate editor.
    resources :relations, only: %i[ index show create update destroy ]
    resources :ownership_tags, only: %i[ index show create update destroy ]
    resources :ownerships, only: %i[ index show create update destroy ]
    resources :memberships, only: %i[ index new create update destroy ], path: "members"
    # The universe backup is one admin-only download. Its page explains what the
    # archive holds and what this slice deliberately leaves out; the download is a
    # GET because it reads the universe and writes no record.
    resource :backup, only: :show, controller: "universe_backups"
    get "backup/download", to: "universe_backups#download", as: :backup_download
    # One conversation per record. `show` is a guest-readable read of an
    # append-only thread; it never creates anything. The "Discuss" control on a
    # record's details page POSTs to `create`, which finds or creates the thread
    # and redirects to it, so no GET ever writes. Replies post to their own
    # nested action rather than to the thread's `show`.
    resources :discussions, only: %i[ show create ] do
      resources :messages, only: :create, controller: "messages"
    end
    resources :event_tags, only: %i[ index show create update destroy ]
    # An Event is modal-edited like the four above, and its `new` action built a
    # `@events_for_select` collection that only its missing template read.
    resources :events, only: %i[ index show create update destroy ]
    get "timeline", to: "timeline#index", as: :timeline
    # A read-only view of the universe's Location hierarchy and Routes.
    get "map", to: "maps#index", as: :map
    # One author's remembered changes for this universe. `apply`, `submit`, and
    # `discard` are three POSTs rather than a `resources` verb list: each is a
    # decision the author makes about their own pending work, and none of them is
    # idempotent — an `apply` writes records, a `submit` hands the draft over to a
    # reviewer, and a `discard` closes the draft. All three answer with a redirect,
    # as the HTML flow requires. `submit` is the `github`-mode one and carries the
    # author's optional message; `apply` is what the other draft-based mode does
    # instead, and each refuses the other mode's answer rather than only hiding the
    # control. The page has no `create` or `destroy` because a draft is opened by
    # the remembering path (`Draft.open_for!`) and is never deleted, only moved to
    # another status.
    #
    # **A remembered change has a `destroy` of its own**, nested under the draft it
    # belongs to: dropping one change is the per-change way out of a draft, and it
    # is the only `DELETE` here. It removes the change rather than changing the
    # draft's status, and it is allowed only while the draft is a working draft —
    # see `DraftChangesController` and ADR 0036.
    resources :drafts, only: %i[ index show ] do
      post :apply, on: :member
      post :submit, on: :member
      post :discard, on: :member
      resources :changes, only: :destroy, controller: "draft_changes"
    end
    # What a reviewer answers: somebody else's submitted draft, and the one
    # decision that can be made about it. `approve` and `reject` are POSTs for
    # the reason `apply` and `discard` are: an approval writes every remembered
    # change and a rejection closes the submission, and neither is idempotent.
    # `approve` is also the action a conflict page posts back to, so it is
    # reached twice on that journey. Every action here asks for `admin` on the
    # universe, so the reader queue is the owner and the admins and nobody else.
    resources :review_requests, only: %i[ index show ] do
      post :approve, on: :member
      post :reject, on: :member
    end
    # What happened to this universe's content: every closed draft, grouped by the day
    # it closed. A `get` and not a `resources` collection, because there is one page
    # and no member of its own to address — the drafts it lists already have theirs.
    # It asks for `admin` on the universe, like the review queue, because it reads
    # every author's work rather than the reader's own pending work.
    get "history", to: "histories#index", as: :history
    # Who has changed this universe, and what one of them changed. Two reads rather
    # than one page with a filter: the sidebar figure has to count people and the
    # list's own figure has to count changes, and a filtered universe-wide page would
    # have to be right about both in its chrome. The per-person page is the change
    # history narrowed to an author, and it asks for `admin` like the history it reuses.
    resources :collaborators, only: %i[ index show ]
    # Whether this reader is editing this universe right now. It is a session
    # claim rather than a record, so it is a singleton `resource` with the two
    # verbs that begin and end one — the same shape `resource :session` uses for
    # signing in and out. It deliberately has no `show`: the universe page renders
    # the current state, and a GET that mutates nothing must not be a way to start
    # one. Neither action decides whether a mutation is remembered; `DraftMutation`
    # does that, in a draft-based universe, on every request (ADR 0022).
    resource :editing, controller: "draft_editing", only: %i[ create destroy ], path: "editing"
    # The token-management page is HTML — list and revoke only; a token's bearer
    # value is shown once at creation and never re-issued. JSON-only mutations
    # live under `namespace :api` above.
    resources :api_tokens, only: %i[ index destroy ]
  end

  # The external-tool surface. It is JSON-only, authenticated by a bearer token
  # rather than a session, and every route stays inside a universe scope.
  namespace :api do
    scope "u/:universe_slug", as: :universe do
      resources :characters, only: %i[ index show create update destroy ]
      # Story-scoped surface: read for sections and their tags, and read plus the
      # write mutations — scenes can be created, edited, moved, regrouped, and
      # deleted through this surface — for scenes themselves.
      resources :stories, only: %i[ index show create update destroy ] do
        resources :sections, only: %i[ index show ]
        resources :scenes, only: %i[ index show create update destroy ] do
          patch :move, on: :member
          patch :group, on: :collection
          resources :scene_elements, path: "elements", only: %i[ index ]
        end
        resources :section_tags, only: %i[ index show ]
        resources :scene_tags, only: %i[ index show ]
      end
      # Universe-scoped surface: read for the shared world records, and read plus
      # create/update/destroy for the link records an agent can originate today.
      resources :locations, only: %i[ index show ]
      resources :routes, only: %i[ index show create update destroy ]
      resources :items, only: %i[ index show ]
      resources :events, only: %i[ index show ]
      resources :relations, only: %i[ index show create update destroy ]
      resources :ownerships, only: %i[ index show create update destroy ]
      resources :character_tags, only: %i[ index show ]
      resources :location_tags, only: %i[ index show ]
      resources :item_tags, only: %i[ index show ]
      resources :event_tags, only: %i[ index show ]
      resources :relation_tags, only: %i[ index show ]
      resources :ownership_tags, only: %i[ index show ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
  root "universes#index"
end
