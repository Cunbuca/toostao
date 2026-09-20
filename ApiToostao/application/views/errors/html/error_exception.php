<?php
 /*//codigo original do CI
defined('BASEPATH') OR exit('No direct script access allowed');
?>

<div style="border:1px solid #990000;padding-left:20px;margin:0 0 10px 0;">

<h4>An uncaught Exception was encountered</h4>

<p>Type: <?php echo get_class($exception); ?></p>
<p>Message: <?php echo $message; ?></p>
<p>Filename: <?php echo $exception->getFile(); ?></p>
<p>Line Number: <?php echo $exception->getLine(); ?></p>

<?php if (defined('SHOW_DEBUG_BACKTRACE') && SHOW_DEBUG_BACKTRACE === TRUE): ?>

	<p>Backtrace:</p>
	<?php foreach ($exception->getTrace() as $error): ?>

		<?php if (isset($error['file']) && strpos($error['file'], realpath(BASEPATH)) !== 0): ?>

			<p style="margin-left:10px">
			File: <?php echo $error['file']; ?><br />
			Line: <?php echo $error['line']; ?><br />
			Function: <?php echo $error['function']; ?>
			</p>
		<?php endif ?>

	<?php endforeach ?>

<?php endif ?>

</div>
*/
defined('BASEPATH') OR exit('No direct script access allowed');

if (ENVIRONMENT === 'testing' || !is_cli()) {
    header('Content-Type: application/json; charset=utf-8');
    http_response_code(500); // Define o status HTTP de erro no servidor

    echo json_encode([
        'status'    => false,
        'type'      => 'Uncaught Exception',
        'exception' => get_class($exception),
        'message'   => $exception->getMessage(),
        'filename'  => $exception->getFile(),
        'line'      => $exception->getLine(),
        'backtrace' => array_map(function($trace) {
            return [
                'file'     => isset($trace['file']) ? $trace['file'] : 'internal',
                'line'     => isset($trace['line']) ? $trace['line'] : 0,
                'function' => isset($trace['function']) ? $trace['function'] : 'unknown'
            ];
        }, $exception->getTrace())
    ], JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);
    
    exit(1); // Finaliza a execução imediatamente pois Exceptions travam o PHP
} else {
    echo "Uncaught Exception: " . $exception->getMessage() . " in " . $exception->getFile() . " on line " . $exception->getLine() . "\n";
}