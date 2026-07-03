<h1>Atualizar Perfil</h1>

<?php \App\Helpers\Flash::display(); ?>

<div id="msg"></div>

<form action="" method="POST" id="form-editprofiler" enctype="multipart/form-data">
    <?= \App\Helpers\Csrf::field() ?>
    <input type="hidden" name="id" value="<?= (int) $_SESSION['user_id']; ?>">

<?php
    /** @var array $profile */
    $oldImage = (! empty($profile['image']))
        ? \Core\Config::url() . \Core\Config::PATH_USER_IMAGE . $_SESSION['user_id'] . "/" . $profile['image']
        : \Core\Config::url() . \Core\Config::PATH_USER_IMAGE . "default.png";
?>
    <span id="preview-img">
        <img src="<?php echo esc($oldImage); ?>" alt="Imagem" style="width: 100px; height: 100px;">
    </span><br><br>

    <label for="image">Imagem</label><br>
    <input type="file" id="image" name="image" onchange="inputFileValImg()" accept="image/png, image/jpeg, image/jpg" ><br><br>
    <label for="name">Nome</label><br>
    <input type="text" id="name" name="name" placeholder="Digite o nome completo" value="<?= esc($profile['name']) ?>" required><br><br>
    <label for="email">E-mail</label><br>
    <input type="email" id="email" name="email" placeholder="Digite o e-mail" value="<?= esc($profile['email']) ?>" required><br><br>
    <label for="user">Usuário</label><br>
    <input type="text" id="user" name="user" oninput="toUpperCase(event)" placeholder="Digite o usuário" value="<?= esc($profile['user']) ?>" required><br><br>
    <label for="password">Senha</label><br>
    <input type="password" id="password" name="password" placeholder="Digite a senha" value="<?= esc($profile['password']) ?>" required><br><br>

    <button type="submit" name="send_edit_profile" value="Atualizar">Atualizar</button>
</form>

<script src="<?= \Core\Config::url() . '/assets/js/toUpper.js'?>"></script>