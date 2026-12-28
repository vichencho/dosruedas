create index wksp_wsdosrm.idx_notif_relanzar on
    wksp_wsdosrm.drm_tnotificacion (
        notif_relanzar,
        notif_fecha_ultimo_relance
    );


-- sqlcl_snapshot {"hash":"48b702c5fb952cd8b730e8593d0f706191c3f884","type":"INDEX","name":"IDX_NOTIF_RELANZAR","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_NOTIF_RELANZAR</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TNOTIFICACION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_RELANZAR</NAME>\n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_FECHA_ULTIMO_RELANCE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}