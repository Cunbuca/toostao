<?php 
/* //codigo original do CI
defined('BASEPATH') OR exit('No direct script access allowed');
?>

<div style="border:1px solid #990000;padding-left:20px;margin:0 0 10px 0;">

<h4>A PHP Error was encountered</h4>

<p>Severity: <?php echo $severity; ?></p>
<p>Message:  <?php echo $message; ?></p>
<p>Filename: <?php echo $filepath; ?></p>
<p>Line Number: <?php echo $line; ?></p>

<?php if (defined('SHOW_DEBUG_BACKTRACE') && SHOW_DEBUG_BACKTRACE === TRUE): ?>

	<p>Backtrace:</p>
	<?php foreach (debug_backtrace() as $error): ?>

		<?php if (isset($error['file']) && strpos($error['file'], realpath(BASEPATH)) !== 0): ?>

			<p style="margin-left:10px">
			File: <?php echo $error['file'] ?><br />
			Line: <?php echo $error['line'] ?><br />
			Function: <?php echo $error['function'] ?>
			</p>

		<?php endif ?>

	<?php endforeach ?>

<?php endif ?>
</div>
*/

defined('BASEPATH') OR exit('No direct script access allowed');

// Garante que o cabeçalho seja JSON se estiver em ambiente de teste ou API
if (ENVIRONMENT === 'testing' || !is_cli()) {
    header('Content-Type: application/json; charset=utf-8');
    
    echo json_encode([
        'status'    => false,
        'type'      => 'PHP Error',
        'severity'  => $severity,
        'message'   => $message,
        'filename'  => $filepath,
        'line'      => $line
    ], JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);
    
    // O CodeIgniter continuará a execução após um Warning, mas para testes
    // se você quiser interromper o script no primeiro erro, descomente a linha abaixo:
    // exit(1); 
} else {
    // Mantém um fallback simples caso queira rodar via terminal (CLI)
    echo "PHP Error: [{$severity}] {$message} in {$filepath} on line {$line}\n";
}
?>