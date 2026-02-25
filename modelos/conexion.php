<?php

class Conexion{

	static public function conectar(){

		$link = new PDO(
			"mysql:host=localhost;dbname=inventario_wsl;charset=utf8",
			"root",
			"",
			array(
				PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
				PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
				PDO::ATTR_EMULATE_PREPARES => false,
				PDO::ATTR_PERSISTENT => true
			)
		);

		$link->exec("set names utf8");

		return $link;

	}

}
