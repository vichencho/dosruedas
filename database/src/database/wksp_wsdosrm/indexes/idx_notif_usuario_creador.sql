create index wksp_wsdosrm.idx_notif_usuario_creador on
    wksp_wsdosrm.drm_tnotificacion (
        notif_tusuario_creador
    );


-- sqlcl_snapshot {"hash":"ed4c40aadd151ad88931f9d764a1b6a04dce2776","type":"INDEX","name":"IDX_NOTIF_USUARIO_CREADOR","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_NOTIF_USUARIO_CREADOR</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TNOTIFICACION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_TUSUARIO_CREADOR</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}