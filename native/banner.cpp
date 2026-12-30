// Optional VA-API player for Wayland/OpenGL. libmpv uses the compositor's
// display and Qt's current EGL context instead of opening the first DRM node.
#include <QElapsedTimer>
#include <QGuiApplication>
#include <QLoggingCategory>
#include <QOpenGLContext>
#include <QOpenGLFramebufferObject>
#include <QOpenGLFunctions>
#include <QQmlExtensionPlugin>
#include <QQuickFramebufferObject>
#include <QQuickOpenGLUtils>
#include <QRegularExpression>
#include <QUrl>
#include <clocale>
#include <mpv/client.h>
#include <mpv/render_gl.h>

Q_LOGGING_CATEGORY(bannerLog, "controlcenter.banner", QtWarningMsg)

class BannerItem : public QQuickFramebufferObject {
    Q_OBJECT
    Q_PROPERTY(QUrl clipUrl MEMBER clipUrl REQUIRED)
public:
    BannerItem() {
        // libmpv checks the process-wide C numeric locale, even when the
        // decimal separator is already a dot. Set it once on the GUI thread
        // before creating any player. QLocale still formats the shell UI.
        static const auto numeric = std::setlocale(LC_NUMERIC, "C");
        Q_UNUSED(numeric)
    }
    QUrl clipUrl;
    Renderer *createRenderer() const override;

signals:
    void playerFailed();
};

// All GL operations and teardown belong to Qt's render thread. The player's
// callback only posts a repaint to the GUI thread, never retaining the item.
class BannerRenderer final : public QObject, public QQuickFramebufferObject::Renderer {
    Q_OBJECT
    mpv_handle *player = nullptr;
    mpv_render_context *context = nullptr;
    QByteArray path;
    bool started = false;
    bool painted = false;
    const bool trace = bannerLog().isDebugEnabled();
    QElapsedTimer elapsed;
    int frames = 0;

    static void *resolve(void *, const char *name) {
        return reinterpret_cast<void *>(QOpenGLContext::currentContext()->getProcAddress(name));
    }

    bool start() {
        auto *wayland = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
        if (!wayland || path.isEmpty()) return false;
        player = mpv_create();
        if (!player) return false;
        const char *options[][2] = {
            {"config", "no"}, {"load-scripts", "no"}, {"ytdl", "no"}, {"osc", "no"},
            {"load-auto-profiles", "no"}, {"load-console", "no"}, {"load-commands", "no"},
            {"load-context-menu", "no"}, {"load-positioning", "no"}, {"load-select", "no"},
            {"load-stats-overlay", "no"}, {"access-references", "no"},
            {"demuxer", "lavf"}, {"demuxer-lavf-format", "mov"},
            {"demuxer-lavf-o", "protocol_whitelist=file"},
            {"audio", "no"}, {"sub", "no"}, {"sub-auto", "no"}, {"audio-file-auto", "no"},
            {"vo", "libmpv"}, {"hwdec", "vaapi"}, {"gpu-hwdec-interop", "vaapi"},
            {"hwdec-extra-frames", "3"}, {"loop-file", "inf"}, {"panscan", "1"},
            {"profile", "fast"}, {"scale", "bilinear"}, {"dscale", "bilinear"},
            {"demuxer-max-bytes", "1MiB"}, {"demuxer-max-back-bytes", "0"},
            {"demuxer-readahead-secs", "0.5"}, {"vd-lavc-threads", "2"}
        };
        for (const auto &option : options) {
            if (mpv_set_option_string(player, option[0], option[1]) < 0) {
                qWarning() << "Control Center: unsupported mpv option" << option[0];
                return false;
            }
        }
        if (mpv_initialize(player) < 0) return false;
        if (trace) {
            mpv_observe_property(player, 1, "hwdec-current", MPV_FORMAT_STRING);
            mpv_observe_property(player, 2, "frame-drop-count", MPV_FORMAT_INT64);
        }
        mpv_opengl_init_params gl{resolve, nullptr};
        mpv_render_param params[] = {
            {MPV_RENDER_PARAM_API_TYPE, const_cast<char *>(MPV_RENDER_API_TYPE_OPENGL)},
            {MPV_RENDER_PARAM_OPENGL_INIT_PARAMS, &gl},
            {MPV_RENDER_PARAM_WL_DISPLAY, wayland->display()}, {}
        };
        if (mpv_render_context_create(&context, player, params) < 0) return false;
        mpv_render_context_set_update_callback(context, [](void *self) {
            emit static_cast<BannerRenderer *>(self)->frameReady();
        }, this);
        const char *load[] = {"loadfile", path.constData(), nullptr};
        return mpv_command_async(player, 0, load) >= 0;
    }

    // Drain nonblocking events on redraw. Do not query the core synchronously
    // from Qt's render thread or log paths and arbitrary media metadata.
    void drainEvents() {
        while (auto *event = mpv_wait_event(player, 0)) {
            if (event->event_id == MPV_EVENT_NONE) break;
            if (event->event_id != MPV_EVENT_PROPERTY_CHANGE) continue;
            auto *prop = static_cast<mpv_event_property *>(event->data);
            if (prop->format == MPV_FORMAT_STRING)
                qCDebug(bannerLog) << "decoder" << *static_cast<char **>(prop->data);
            if (prop->format == MPV_FORMAT_INT64)
                qCDebug(bannerLog) << "dropped" << *static_cast<int64_t *>(prop->data);
        }
    }

public:
    explicit BannerRenderer(const BannerItem *item) {
        connect(this, &BannerRenderer::frameReady, item, &QQuickItem::update, Qt::QueuedConnection);
        connect(this, &BannerRenderer::failed, item, &BannerItem::playerFailed, Qt::QueuedConnection);
        const auto &url = item->clipUrl;
        static const QRegularExpression name(QStringLiteral(R"(^\d{1,20}-\d{1,20}-\d{1,20}-\d{1,20}\.mp4\z)"));
        if (url.isLocalFile() && url.host().isEmpty() && name.match(url.fileName()).hasMatch())
            path = url.toLocalFile().toUtf8();
    }

    ~BannerRenderer() override {
        if (frames) qCDebug(bannerLog) << frames << "frames in" << elapsed.elapsed() << "ms";
        if (context) {
            mpv_render_context_set_update_callback(context, nullptr, nullptr);
            mpv_render_context_free(context);
        }
        if (player) mpv_terminate_destroy(player);
    }

    void render() override {
        QQuickOpenGLUtils::resetOpenGLState();
        if (!started) {
            started = true;
            if (!start()) {
                qWarning() << "Control Center: unable to initialize wallpaper player";
                emit failed();
            }
        }
        if (context) {
            drainEvents();
            mpv_render_context_update(context);
            mpv_render_frame_info info{};
            mpv_render_context_get_info(context, {MPV_RENDER_PARAM_NEXT_FRAME_INFO, &info});
            if (info.flags & MPV_RENDER_FRAME_INFO_PRESENT) {
                painted = true;
                if (trace && !(info.flags & (MPV_RENDER_FRAME_INFO_REDRAW | MPV_RENDER_FRAME_INFO_REPEAT))) {
                    if (frames++ == 0) elapsed.start();
                }
            }
        }
        if (painted) {
            auto *buffer = framebufferObject();
            mpv_opengl_fbo fbo{int(buffer->handle()), buffer->width(), buffer->height(), 0};
            int block = 0;
            mpv_render_param params[] = {
                {MPV_RENDER_PARAM_OPENGL_FBO, &fbo},
                {MPV_RENDER_PARAM_BLOCK_FOR_TARGET_TIME, &block}, {}
            };
            mpv_render_context_render(context, params);
        } else {
            auto *gl = QOpenGLContext::currentContext()->functions();
            gl->glClearColor(0, 0, 0, 0);
            gl->glClear(GL_COLOR_BUFFER_BIT);
        }
        QQuickOpenGLUtils::resetOpenGLState();
    }

signals:
    void frameReady();
    void failed();
};

QQuickFramebufferObject::Renderer *BannerItem::createRenderer() const {
    return new BannerRenderer(this);
}

class BannerPlugin final : public QQmlExtensionPlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)
public:
    void registerTypes(const char *uri) override {
        qmlRegisterType<BannerItem>(uri, 1, 0, "BannerVideo");
    }
};

#include "banner.moc"
