<?php 
/* Original CodeIgniter template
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

// Return JSON errors in test and API environments.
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
    
    // Uncomment the following line to stop execution at the first warning.
    // exit(1);
} else {
    // Provide a simple fallback for command-line execution.
    echo "PHP Error: [{$severity}] {$message} in {$filepath} on line {$line}\n";
}
?>