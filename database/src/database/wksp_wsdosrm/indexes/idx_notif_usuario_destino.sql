create index wksp_wsdosrm.idx_notif_usuario_destino on
    wksp_wsdosrm.drm_tnotificacion (
        notif_tusuario_destino
    );


-- sqlcl_snapshot {"hash":"b867bcadb8bdbb4d015001ece28323fdd7f45aa7","type":"INDEX","name":"IDX_NOTIF_USUARIO_DESTINO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_NOTIF_USUARIO_DESTINO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TNOTIFICACION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_TUSUARIO_DESTINO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}