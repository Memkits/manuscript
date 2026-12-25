
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states store.:states
                drafts store.:drafts
                pointer store.:pointer
                mono? $ match (get drafts pointer)
                  (:some draft) draft.:mono?
                  (:none) false
              div
                {} $ :class-name $ str-spaced css/global css/fullscreen css/row
                div
                  {} $ :class-name style-side-container
                  list->
                    {} $ :style $ {}
                      :height $ + 120 $ * 32 (.len drafts)
                    -> drafts distinct-values (&set:to-list)
                      sort $ fn (a b)
                        if (blank? a.:text)
                          if (blank? b.:text) 0 -1
                          if (blank? b.:text) 1 $ - b.:touch-id a.:touch-id
                      map-indexed $ fn (idx draft)
                        [] draft.:id $ comp-title draft idx pointer
                textarea $ {}
                  :value $ match (get drafts pointer)
                    (:some draft) draft.:text
                    (:none) |
                  :spellcheck $ not mono?
                  :style $ if mono?
                    {} (:font-family ui/font-code) (:font-size |14px)
                    {}
                  :class-name $ str-spaced css/flex css/textarea |text style-textbox
                  :placeholder |new...
                  :on-input $ fn (event dispatch!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    dispatch! $ app.schema/Op :text $ event-value event
                comp-mono mono?
                comp-typed-reel (>> states :reel) reel ({}) on-control!
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-mono $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-mono (mono?)
            span
              {}
                :class-name $ str-spaced css/font-code style-mono-mark
                :style $ {} $ :color
                  if mono? (hsl 0 0 40) (hsl 0 0 90)
                :on-click $ fn (event dispatch!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                  dispatch! $ app.schema/Op :mono
              <> |Mono
          :schema $ quote $ Fn Bool (-> respo.schema/Component)
        'comp-title $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-title (draft idx pointer)
            let
                draft-id draft.:id
                text draft.:text
              div
                {} (:class-name style-title)
                  :style $ if (= pointer draft-id)
                    {}
                      :background-color $ hsl 0 0 100 $ Some 0.2
                      :top $ + 16 $ * idx 32
                    {} (:background-color |transparent)
                      :top $ + 16 $ * idx 32
                  :on-click $ fn (event dispatch!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    dispatch! $ app.schema/Op :pointer draft-id
                    focus-text!
                if (blank? text)
                  <> |new... $ {} $ :color
                    hsl 0 0 100 $ Some 0.3
                  let
                      title $ .unwrap-or
                        first $ split-lines text
                        , |
                    if (blank? title)
                      <> |<private> $ {}
                        :color $ hsl 0 0 80 $ Some 0.5
                        :font-style |italic
                      <> title $ {} $ :color |white
          :schema $ quote $ Fn app.schema/Draft Number String (-> respo.schema/Component) (:features :js-ffi)
        'event-value $ %{} 'CodeEntry
          :code $ quote $ defn event-value (event)
            decode-map-as (:value event) 'String
          :schema $ quote $ Fn respo.schema/RespoEvent (-> String)
        'style-mono-mark $ %{} 'CodeEntry
          :code $ quote $ defstyle style-mono-mark
            {} $ |& $ {} (:position |absolute) (:right |8px) (:bottom |8px) (:cursor |pointer)
          :schema $ quote String
        'style-side-container $ %{} 'CodeEntry
          :code $ quote $ defstyle style-side-container
            {} $ |& $ {} (:width |240px)
              :background-color $ hsl 170 35 24
              :position |relative
              :color |white
              :overflow |auto
          :schema $ quote String
        'style-textbox $ %{} 'CodeEntry
          :code $ quote $ defstyle style-textbox
            {} $ |& $ {} (:border |none) (:line-height |1.6em) (:font-size |16px) (:outline |none) (:background-color |white) (:resize |none) (:padding "|16px 8px") (:padding-bottom |400px)
          :schema $ quote String
        'style-title $ %{} 'CodeEntry
          :code $ quote $ defstyle style-title
            {} $ |& $ {} (:padding "|0 8px") (:line-height |32px) (:white-space |nowrap) (:overflow |hidden) (:text-overflow |ellipsis) (:cursor |pointer) (:transition-duration |300ms) (:transition-property |top) (:position |absolute) (:width |100%)
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.css :as css)
          respo.css :refer $ defstyle
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp >> list-> <> div textarea span
          reel.comp.reel :refer $ comp-typed-reel
          app.util :refer $ focus-text!
          app.schema :as app.schema
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} $ :storage-key |manuscript
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*mounted? $ %{} 'CodeEntry
          :code $ quote $ defref *mounted? false
          :schema $ quote $ Ref Bool
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel app.schema/store)
          :schema $ quote $ Ref (typed/State app.schema/Op app.schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            dispatch-resolved! op
          :schema $ quote $ Fn app.schema/Op (-> Unit) (:features :io :js-ffi :state)
        'dispatch-resolved! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch-resolved! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (host/now-ms)
            when @*mounted? $ render-app!
            , &unit
          :schema $ quote $ Fn app.schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            match
              storage-get $ .unwrap $ get config/site :storage-key
              (:some raw)
                match (try-parse-cirru-edn-as raw app.schema/Store)
                  (:ok store)
                    dispatch! $ app.schema/Op :hydrate-storage store
                  (:err _) &unit
              (:none) &unit
            reset! *mounted? true
            render-app!
            listen-devtools! |k on-control!
            set-before-unload! $ fn (event) (persist-storage!)
            repeat! 60 persist-storage!
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ dom/query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch-resolved! control)
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ :store @*reel
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel app.schema/store
                render-app!
                let
                    hud-ok! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                  hud-ok! |ok~ |Ok
                , &unit
              do
                let
                    hud-err! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit) (:features :io :js-ffi)
                  hud-err! |error build-errors
                , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'repeat! $ %{} 'CodeEntry
          :code $ quote $ defn repeat! (duration callback)
            set-interval! callback $ * 1000 duration
          :schema $ quote $ Fn Number
            Fn (-> Unit) (:features :state)
            -> Number
            :features :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as app.schema
          reel.util :refer $ listen-devtools!
          reel.typed :as typed
          js-ffi.shared :as host
          respo.ffi.browser :as dom
          app.config :as config
          |./calcit.build-errors.mjs :default build-errors
          |bottom-tip :default hud!
          js-ffi.browser :refer $ set-before-unload! set-interval! storage-get storage-set!
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Draft $ %{} 'CodeEntry
          :code $ quote $ defstruct Draft (:id String) (:text String) (:touch-id Number) (:mono? Bool)
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) String
            :text String
            :pointer String
            :hydrate-storage app.schema/Store
            :mono
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :schema $ quote UnionDef
        'StateValue $ %{} 'CodeEntry
          :code $ quote $ defunion StateValue String (Map respo.schema/CoordKey StateValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
            :drafts $ Map String app.schema/Draft
            :pointer String
            :version String
          :schema $ quote StructDef
        'config $ %{} 'CodeEntry
          :code $ quote $ def config
            {} $ :storage-key |manuscript
          :schema $ quote $ Map Tag String
        'decode-draft $ %{} 'CodeEntry
          :code $ quote $ defn decode-draft (raw)
            match (try-decode-map-as raw Draft)
              (:ok d) d
              (:err _)
                decode-map-as
                  select-keys
                    match (try-struct->map raw)
                      (:some m) m
                      (:none)
                        decode-map-as raw $ Map Tag Dynamic
                    [] :id :text :touch-id :mono?
                  , Draft
          :schema $ quote $ Fn Input (-> Draft) (:generics Input) (:open :decode)
        'decode-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-store (raw)
            let
                data $ match (try-struct->map raw)
                  (:some m) m
                  (:none)
                    decode-map-as raw $ Map Tag Dynamic
                drafts $ decode-map-as
                  .unwrap $ get data :drafts
                  Map String Dynamic
                checked-drafts $ filter-map-kv drafts $ fn (key value)
                  let
                      draft $ decode-draft value
                    if
                      = key $ :id draft
                      MapEntryDecision :keep key draft
                      raise "|Draft key and ID differ"
                states $ decode-map-as
                  .unwrap $ get data :states
                  Map respo.schema/CoordKey app.schema/StateValue
                pointer $ decode-map-as
                  .unwrap $ get data :pointer
                  , 'String
                version $ decode-map-as
                  .unwrap $ get data :version
                  , 'String
              Store :states states :drafts checked-drafts :pointer pointer :version version
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |state-values)
            :code $ quote $ let
                raw $ &{} :states
                  {} $ :draft |hello
                  , :drafts ({}) :pointer |p :version |v
                store $ app.schema/decode-store raw
                states $ :states store
                nested $ app.schema/decode-store $ assoc raw :states
                  {} $ :editor $ {} (:data |nested)
              assert= (Some |hello) (get states :draft)
              assert= |v $ :version nested
              assert |reject-non-string-state $ try
                do
                  app.schema/decode-store $ assoc raw :states $ {} (:draft 1)
                  , false
                fn (error) true
            :tags $ #{} :unit
        'draft $ %{} 'CodeEntry
          :code $ quote $ def draft
            Draft :id | :text | :touch-id 0 :mono? false
          :schema $ quote Draft
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states ({}) :drafts
              {} $ |zero $ Draft :id |zero :text | :touch-id 0 :mono? false
              , :pointer |zero :version |
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            let
                pointer store.:pointer
              match op
                (:states cursor state)
                  assoc store :states $ decode-map-as (update-state-tree store.:states cursor state) (Map respo.schema/CoordKey app.schema/StateValue)
                (:text text)
                  let
                      drafts store.:drafts
                      changed-draft $ match (get drafts pointer)
                        (:some draft)
                          -> draft (assoc :text text) (assoc :touch-id op-time)
                        (:none)
                          app.schema/Draft :id pointer :text text :touch-id op-time :mono? false
                      changed-drafts $ assoc drafts pointer changed-draft
                      empty-drafts $ -> changed-drafts distinct-values $ filter
                        fn (draft) (blank? draft.:text)
                      next-drafts $ cond
                          = 1 $ .len empty-drafts
                          , changed-drafts
                        (empty? empty-drafts)
                          assoc changed-drafts op-id $ app.schema/Draft :id op-id :text | :touch-id op-time :mono? false
                        true $ let
                            empty-ids $ -> empty-drafts
                              map $ fn (draft) draft.:id
                              filter $ fn (draft-id) (not= draft-id pointer)
                          .fold (&set:to-list empty-ids) changed-drafts $ fn (remaining id) (.dissoc remaining id)
                    assoc store :drafts next-drafts
                (:pointer pointer-id) (assoc store :pointer pointer-id)
                (:hydrate-storage data) data
                (:mono)
                  match (get store.:drafts pointer)
                    (:some draft)
                      assoc store :drafts $ assoc store.:drafts pointer $ assoc draft :mono? (not draft.:mono?)
                    (:none) store
          :schema $ quote $ Fn schema/Store schema/Op String Number (-> schema/Store) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require
          respo.cursor :refer $ update-state-tree
          app.schema :as schema
    'app.util $ %{} 'FileEntry
      :defs $ {} $ 'focus-text!
        %{} 'CodeEntry
          :code $ quote $ defn focus-text! ()
            request-animation-frame! $ fn (timestamp)
              match (query-selector |.text)
                (:some element) (element-focus! element)
                (:none) &unit
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.util $ :require
          js-ffi.browser :refer $ element-focus! query-selector request-animation-frame!
