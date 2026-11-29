List<String> nomesContas = new List<String>{
    'Padaria Pão Dourado',
    'Família Almeida Oliveira',
    'Clínica Vida Plena',
    'Condomínio Serra Verde',
    'Mercado Bom Preço',
    'Residência Silva Santos',
    'Academia Força Total',
    'Família Rodrigues Martins',
    'Pousada Vale do Sol',
    'Farmácia Bem Estar',
    'Casa de Campo Ribeiro',
    'Oficina Mecânica União',
    'Família Pereira Gomes',
    'Restaurante Sabor da Serra',
    'Residência Azevedo Neto'
};

List<String> tiposImovel = new List<String>{
    'Comercial', 'Residencial', 'Comercial', 'Residencial', 'Comercial',
    'Residencial', 'Comercial', 'Residencial', 'Comercial', 'Comercial',
    'Residencial', 'Comercial', 'Residencial', 'Comercial', 'Residencial'
};

List<String> primeirosNomes = new List<String>{
    'Marina', 'Marcos', 'Renata', 'Carlos', 'Roberto',
    'Patrícia', 'Thiago', 'Juliana', 'Fernando', 'Camila',
    'Gustavo', 'André', 'Beatriz', 'Lucas', 'Ricardo'
};

List<String> sobrenomes = new List<String>{
    'Costa', 'Oliveira', 'Souza', 'Lima', 'Ferreira',
    'Santos', 'Mendes', 'Martins', 'Rocha', 'Nogueira',
    'Ribeiro', 'Carvalho', 'Gomes', 'Barbosa', 'Azevedo'
};

List<Account> contas = new List<Account>();
for (Integer i = 0; i < nomesContas.size(); i++) {
    contas.add(new Account(
        Name = nomesContas[i],
        Phone = '(24) 998' + String.valueOf(10 + i) + '-' + String.valueOf(1000 + (i * 173)),
        Industry = (tiposImovel[i] == 'Comercial') ? 'Retail' : 'Other'
    ));
}
insert contas;

List<Contact> contatos = new List<Contact>();
for (Integer i = 0; i < contas.size(); i++) {
    String emailSlug = (primeirosNomes[i] + '.' + sobrenomes[i]).toLowerCase()
        .replace('í', 'i')
        .replace('é', 'e');
    contatos.add(new Contact(
        FirstName = primeirosNomes[i],
        LastName = sobrenomes[i],
        Email = emailSlug + '@solarmais.example.com',
        Phone = contas[i].Phone,
        AccountId = contas[i].Id
    ));
}
insert contatos;

List<String> statuses = new List<String>{
    'Agendada', 'Solicitada', 'Agendada', 'Concluída', 'Cancelada'
};

List<Visita_T_cnica__c> visitas = new List<Visita_T_cnica__c>();
for (Integer i = 0; i < 50; i++) {
    Integer idx = Math.mod(i, contas.size());
    Integer lote = i / contas.size();
    String tipo = tiposImovel[idx];
    String status = statuses[Math.mod(i, statuses.size())];

    Date dataVisita = Date.today().addDays(1 + Math.mod(i, 7) + (lote * 7));
    Decimal consumo = (tipo == 'Comercial')
        ? (650 + Math.mod(i * 137, 1400))
        : (220 + Math.mod(i * 73, 450));

    visitas.add(new Visita_T_cnica__c(
        Name = contas[idx].Name,
        Conta__c = contas[idx].Id,
        Contato__c = contatos[idx].Id,
        Data_da_visita__c = dataVisita,
        Consumo_mensal_kWh__c = consumo,
        Tipo_de_Im_vel__c = tipo,
        Status__c = status,
        Aprovada_pelo_Cliente__c = (status == 'Concluída' || (status == 'Agendada' && Math.mod(i, 2) == 0))
    ));
}
insert visitas;

System.debug('Criadas ' + contas.size() + ' contas, ' + contatos.size() + ' contatos e ' + visitas.size() + ' visitas.');