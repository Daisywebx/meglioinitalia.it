<?php
declare(strict_types=1);
?>
<?php if (!empty($suggestionChips)): ?>
    <div class="suggestions-row">
        <?php foreach ($suggestionChips as $chip): ?>
            <div class="glass-card p-3 suggestion-chip"
                 data-prompt="<?= h($chip['prompt_text']) ?>"
                 title="<?= h($chip['icon_label'] ?? '') ?>">
                <div class="d-flex align-items-start gap-2">
                    <span class="material-symbols-outlined"><?= h($chip['icon_glyph']) ?></span>
                    <div>
                        <small class="text-<?= h($chip['badge_class']) ?> fw-bold">
                            <?= h($chip['categoria']) ?>
                        </small>
                        <div class="fw-semibold"><?= h($chip['titolo']) ?></div>
                        <p class="small m-0 text-muted"><?= h($chip['descrizione_breve']) ?></p>
                    </div>
                </div>
            </div>
        <?php endforeach; ?>
    </div>
<?php endif; ?>