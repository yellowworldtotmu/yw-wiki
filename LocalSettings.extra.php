// YW Wiki settings that are added to LocalSettings.php at container start.
// This file is a PHP fragment: LocalSettings.php is already in PHP mode.

$wgScriptPath = "";
$wgResourceBasePath = $wgScriptPath;

$wgSitename = "YW Wiki";
$wgMetaNamespace = "YW_Wiki";
$wgDefaultSkin = "vector-2022";
$wgLanguageCode = "en";
$wgCacheDirectory = "$IP/cache";
$wgPingback = false;
$wgEnableEmail = false;
$wgEnableUserEmail = false;
$wgShowExceptionDetails = false;

// Build URLs from the request so the wiki works on the Render URL.
if ( PHP_SAPI !== 'cli' && isset( $_SERVER['HTTP_HOST'] ) ) {
	$scheme = 'http';
	if ( ( $_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '' ) === 'https'
		|| ( !empty( $_SERVER['HTTPS'] ) && $_SERVER['HTTPS'] !== 'off' )
	) {
		$scheme = 'https';
	}
	$wgServer = $scheme . '://' . $_SERVER['HTTP_HOST'];
	$wgCanonicalServer = $wgServer;
}

// The admin passwords are 8 characters long on purpose.
foreach ( $wgPasswordPolicy['policies'] as &$policy ) {
	$policy['MinimalPasswordLength'] = 8;
}
unset( $policy );

// Only administrators may edit pages.
$wgGroupPermissions['*']['edit'] = false;
$wgGroupPermissions['user']['edit'] = false;
$wgGroupPermissions['*']['createpage'] = false;
$wgGroupPermissions['user']['createpage'] = false;
$wgGroupPermissions['*']['createtalk'] = false;
$wgGroupPermissions['user']['createtalk'] = false;
$wgGroupPermissions['*']['move'] = false;
$wgGroupPermissions['user']['move'] = false;
$wgGroupPermissions['*']['writeapi'] = false;
$wgGroupPermissions['user']['writeapi'] = false;

// Media changes are for administrators too.
$wgGroupPermissions['user']['upload'] = false;
$wgGroupPermissions['user']['reupload'] = false;
$wgGroupPermissions['user']['reupload-shared'] = false;
$wgGroupPermissions['user']['movefile'] = false;

// Administrators keep every editing right, including API writes.
$wgGroupPermissions['sysop']['edit'] = true;
$wgGroupPermissions['sysop']['createpage'] = true;
$wgGroupPermissions['sysop']['createtalk'] = true;
$wgGroupPermissions['sysop']['move'] = true;
$wgGroupPermissions['sysop']['writeapi'] = true;
$wgGroupPermissions['sysop']['upload'] = true;
$wgGroupPermissions['sysop']['reupload'] = true;
$wgGroupPermissions['sysop']['movefile'] = true;

$wgEnableUploads = true;
$wgUseInstantCommons = true;

wfLoadSkin( 'Vector' );
wfLoadSkin( 'MonoBook' );

wfLoadExtension( 'CategoryTree' );
wfLoadExtension( 'Cite' );
wfLoadExtension( 'CiteThisPage' );
wfLoadExtension( 'CodeEditor' );
wfLoadExtension( 'ConfirmEdit' );
wfLoadExtension( 'Gadgets' );
wfLoadExtension( 'ImageMap' );
wfLoadExtension( 'InputBox' );
wfLoadExtension( 'Math' );
wfLoadExtension( 'MultimediaViewer' );
wfLoadExtension( 'Nuke' );
wfLoadExtension( 'OATHAuth' );
wfLoadExtension( 'PageImages' );
wfLoadExtension( 'ParserFunctions' );
wfLoadExtension( 'PdfHandler' );
wfLoadExtension( 'Poem' );
wfLoadExtension( 'ReplaceText' );
wfLoadExtension( 'Scribunto' );
wfLoadExtension( 'SecureLinkFixer' );
wfLoadExtension( 'SpamBlacklist' );
wfLoadExtension( 'SyntaxHighlight_GeSHi' );
wfLoadExtension( 'TemplateData' );
wfLoadExtension( 'TextExtracts' );
wfLoadExtension( 'TitleBlacklist' );
wfLoadExtension( 'VisualEditor' );
wfLoadExtension( 'WikiEditor' );

$wgScribuntoDefaultEngine = 'luastandalone';
$wgScribuntoEngineConf['luastandalone']['luaPath'] = '/usr/bin/lua5.1';
