create or replace force editionable view wksp_wsdosrm.hao_vproducto_descripcion (
    producto_id,
    producto_producto,
    marca_marca,
    producto_marca,
    producto_marca_2
) as
    select
        p.producto_id,
        p.producto_producto,
        m.marca_marca,
        p.producto_producto
        || ' '
        || m.marca_marca producto_marca,
        p.producto_producto
        || ' "Marca: '
        || m.marca_marca
        || '"'           producto_marca_2
    from
        hao_tproducto p
        left join drm_tmarca    m on m.marca_id = p.producto_tmarca;


-- sqlcl_snapshot {"hash":"6d5eea8d9ad458140f761c2d33dd20948942156b","type":"VIEW","name":"HAO_VPRODUCTO_DESCRIPCION","schemaName":"WKSP_WSDOSRM","sxml":""}