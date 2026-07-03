<?php

namespace Core;

class ConfigView
{
    private const LAYOUT_PATH = 'app/Shared/Views/Layouts';

    public function __construct(
        private string $viewName,
        private array $viewData = [],
        private string $layout = 'app'
    ) {
    }

    /**
     * Load a page inside the main (logged-in) layout: head + sidebar + content + footer.
     * @return void
     */
    public function loadView(): void
    {
        $this->layout = 'app';
        $this->render();
    }

    /**
     * Load a public page (login, recover, etc.): head + content + footer, without sidebar.
     * @return void
     */
    public function loadViewLogin(): void
    {
        $this->layout = 'auth';
        $this->render();
    }

    /**
     * Render the requested view captured into $content and wrap it with the chosen layout.
     * @return void
     */
    public function render(): void
    {
        $viewFile = "app/{$this->viewName}.php";

        if (! file_exists($viewFile)) {
            die("Erro ao carregar a view: {$this->viewName}.
                Tente novamente ou entre em contato com o administrador: " . Config::admEmail()
            );
        }

        extract($this->viewData, EXTR_SKIP);

        // Capture the page content so the layout can place it in its slot.
        ob_start();
        include $viewFile;
        $content = ob_get_clean();

        include self::LAYOUT_PATH . '/head.php';
        if ($this->layout === 'app') {
            include self::LAYOUT_PATH . '/main.php';
        }
        echo $content;
        include self::LAYOUT_PATH . '/footer.php';
    }
}
