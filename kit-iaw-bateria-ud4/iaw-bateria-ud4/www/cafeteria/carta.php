<?php
declare(strict_types=1);
$titulo = 'Carta · Cafetería';
$platos = require __DIR__ . '/inc/platos.php';
function euros(float $x): string {
    return number_format($x, 2, ',', '.') . ' €';
}
$total = array_sum(array_column($platos, 'precio'));
$vegetarianos = array_filter($platos, fn($p) => $p['vegetariano']);
require __DIR__ . '/inc/cabecera.php';
?>
<h2>La carta</h2>
<ul id="carta">
<?php foreach ($platos as $p): ?>
  <li><?= htmlspecialchars($p['nombre'], ENT_QUOTES, 'UTF-8') ?> — <?= euros($p['precio']) ?></li>
<?php endforeach; ?>
</ul>
<p id="total">Total de la carta: <?= euros($total) ?></p>
<h2>Para vegetarianos</h2>
<ul id="vegetarianos">
<?php foreach ($vegetarianos as $p): ?>
  <li><?= htmlspecialchars($p['nombre'], ENT_QUOTES, 'UTF-8') ?> — <?= euros($p['precio']) ?></li>
<?php endforeach; ?>
</ul>
</body></html>
